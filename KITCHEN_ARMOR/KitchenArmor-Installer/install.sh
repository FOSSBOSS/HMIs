#!/bin/bash
# Configure a Debian 12 ARM64 root filesystem; never writes raw boot sectors.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "$0")" && pwd)
MODE=live
SITE=''
KEY=''
HOSTNAME_NEW=kitchen-linux
usage() { cat <<'HELP'
Usage: sudo ./install.sh --site /path/to/SketchyScore [--admin-key /path/to/public.key] [--hostname NAME] [--image]
  --image  Internal build-image.sh mode (chroot, no running service operations).
  Live mode requires the original Kitchen Armor kernel and Debian 12 ARM64.
  Prompts for a local admin password if the account does not already have one.
HELP
}
while (($#)); do
    case "$1" in
        --site) SITE=${2:?}; shift 2;;
        --admin-key) KEY=${2:?}; shift 2;;
        --hostname) HOSTNAME_NEW=${2:?}; shift 2;;
        --image) MODE=image; shift;;
        -h|--help) usage; exit 0;;
        *) usage >&2; exit 2;;
    esac
done
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
[[ $(dpkg --print-architecture) == arm64 ]] || { echo 'Expected arm64 Debian.' >&2; exit 1; }
. /etc/os-release
[[ ${ID:-} == debian && ${VERSION_CODENAME:-} == bookworm ]] || { echo 'Expected Debian 12 Bookworm.' >&2; exit 1; }
[[ $HOSTNAME_NEW =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$ ]] || { echo 'Invalid hostname.' >&2; exit 1; }
[[ -n $SITE && -f $SITE/index.html && -f $SITE/score.js ]] || { echo 'Provide the extracted SketchyScore site directory (index.html and score.js required).' >&2; exit 1; }
SITE=$(realpath "$SITE")
[[ $SITE != /opt/sketchyscore ]] || { echo 'Provide a source directory other than /opt/sketchyscore.' >&2; exit 1; }
[[ -z $KEY || -f $KEY ]] || { echo 'Public key file missing.' >&2; exit 1; }
if [[ $MODE == live ]]; then
    [[ $(uname -r) == 4.4.126* ]] || { echo 'Unexpected kernel; use only on the tested vendor kernel.' >&2; exit 1; }
    grep -aq 'rockchip,rk3399-evb-rev3-android-lp4' /proc/device-tree/compatible || { echo 'Unexpected device tree.' >&2; exit 1; }
    [[ $(findmnt -no SOURCE /) == /dev/mmcblk0p1 ]] || { echo 'Root must be the expected SD partition. Refusing.' >&2; exit 1; }
    echo 'This updates Debian configuration on the currently booted SD; does not flash eMMC.'
    read -r -p 'Type INSTALL to continue: ' reply
    [[ $reply == INSTALL ]] || exit 1
fi
# Android paranoid networking requires these exact group IDs.
ensure_group() {
    local name=$1 gid=$2 current other
    current=$(getent group "$name" | cut -d: -f3 || true)
    other=$(getent group "$gid" | cut -d: -f1 || true)
    if [[ -n $current && $current != "$gid" || -n $other && $other != "$name" ]]; then
        echo "Group conflict for $name:$gid; resolve manually." >&2; exit 1
    fi
    [[ -n $current ]] || groupadd -g "$gid" "$name"
}
ensure_group aid_inet 3003
ensure_group aid_net_raw 3004
usermod -aG aid_inet,aid_net_raw root
if id _apt >/dev/null 2>&1; then usermod -g aid_inet _apt; fi
# Root on Android may also need these groups in the active process. Re-exec
# a login shell with refreshed groups on live installation if necessary.
if [[ $MODE == live ]] && ! id -G | grep -qw 3003; then
    echo 'Root group changes saved. Re-run from a fresh sudo login (sudo -i).' >&2
    exit 1
fi
export DEBIAN_FRONTEND=noninteractive
apt-get update
mapfile -t packages < "$HERE/config/packages.txt"
apt-get install -y --no-install-recommends "${packages[@]}" systemd-sysv- libpam-systemd- dbus-user-session-
[[ $(readlink -f /sbin/init) != *systemd* ]] || { echo 'SysVinit was not retained; aborting.' >&2; exit 1; }
dpkg-query -W -f='${Status}\n' sysvinit-core | grep -qx 'install ok installed'
if id _apt >/dev/null 2>&1; then usermod -g aid_inet _apt; fi
if id avahi >/dev/null 2>&1; then usermod -aG aid_inet avahi; fi
if ! id kiosk >/dev/null 2>&1; then useradd -m -s /bin/bash kiosk; fi
if ! id admin >/dev/null 2>&1; then useradd -m -s /bin/bash admin; fi
usermod -aG audio,video,dialout,plugdev,aid_inet kiosk
usermod -aG sudo,audio,video,dialout,plugdev,aid_inet,aid_net_raw admin
usermod -s /bin/bash root
# Do not assign or ship a shared password. Preserve an existing admin password.
if [[ $(passwd -S admin | awk '{print $2}') != P ]]; then
    echo 'Set the admin password (also used for sudo).'
    passwd admin
fi
if [[ -n $KEY ]]; then
    install -d -m 700 -o admin -g "$(id -gn admin)" /home/admin/.ssh
    touch /home/admin/.ssh/authorized_keys
    keytext=$(cat "$KEY")
    grep -Fxq -- "$keytext" /home/admin/.ssh/authorized_keys || printf '%s\n' "$keytext" >> /home/admin/.ssh/authorized_keys
    chown admin:"$(id -gn admin)" /home/admin/.ssh/authorized_keys
    chmod 600 /home/admin/.ssh/authorized_keys
fi
# sshd on the Android-derived kernel uses normal Unix credentials. Give the
# privilege separation user network access too if present; do not enable root SSH.
if id sshd >/dev/null 2>&1; then usermod -aG aid_inet sshd; fi
install -d /etc/ssh/sshd_config.d
cat > /etc/ssh/sshd_config.d/60-kitchen-armor.conf <<'CFG'
PermitRootLogin no
CFG
if [[ -n $KEY ]]; then echo 'PasswordAuthentication no' >> /etc/ssh/sshd_config.d/60-kitchen-armor.conf; fi
printf '%s\n' "$HOSTNAME_NEW" > /etc/hostname
if ! grep -q '^127\.0\.1\.1[[:space:]]' /etc/hosts; then
    printf '127.0.1.1\t%s\n' "$HOSTNAME_NEW" >> /etc/hosts
else
    sed -i -E "s/^127\.0\.1\.1[[:space:]].*/127.0.1.1\t$HOSTNAME_NEW/" /etc/hosts
fi
# In a fresh image DHCP is the default. Preserve live network configuration.
if [[ $MODE == image ]]; then
    cat > /etc/network/interfaces <<'CFG'
auto lo
iface lo inet loopback
allow-hotplug eth0
auto eth0
iface eth0 inet dhcp
CFG
fi
# Mark the SD filesystem for the v0.3 initramfs; keep the older marker too.
touch /etc/kitchen-rootfs /etc/kitchen-boot-debian
install -d /opt/sketchyscore
# No --delete: preserve any site files manually added later. Do not serve .git.
rsync -a --exclude='.git' --exclude='.git/' "$SITE/" /opt/sketchyscore/
chown -R root:root /opt/sketchyscore
chmod -R a+rX /opt/sketchyscore
for name in kitchen-gui kitchen-kiosk kitchen-browser kitchen-diagnostics volume.sh; do
    install -m 755 "$HERE/config/$name" "/usr/local/bin/$name"
done
install -m 755 "$HERE/config/kitchen-audio" /usr/local/sbin/kitchen-audio
install -d /etc/default
[[ -f /etc/default/kitchen-armor ]] || install -m 644 "$HERE/config/kitchen-armor.default" /etc/default/kitchen-armor
# Preserve other SysVinit entries. Disable VT gettys (vendor kernel lacks CONFIG_VT).
# Do not install the nonworking autologin ttyGS0 service in fresh images.
[[ -f /etc/inittab ]] || { echo 'Missing SysVinit /etc/inittab.' >&2; exit 1; }
sed -i -E '/^(KS|KG|KB):/d; /^[1-6]:[0-9]+:respawn:.*getty/s/^/#/' /etc/inittab
cat >> /etc/inittab <<'CFG'

# Kitchen Armor: serve local site independently of the compositor/browser.
KS:2345:respawn:/usr/bin/sudo -u admin /usr/bin/python3 -m http.server 8000 --bind 127.0.0.1 --directory /opt/sketchyscore
KG:2345:once:/usr/local/bin/kitchen-gui
KB:2345:once:/usr/local/bin/kitchen-kiosk
CFG
if ! grep -q '^# Kitchen Armor interactive Bash settings' /etc/bash.bashrc; then
    printf '\n' >> /etc/bash.bashrc
    cat "$HERE/config/kitchen-bashrc" >> /etc/bash.bashrc
fi
# Firefox ESR's privileged AutoConfig is distinct from the web content sandbox.
install -d /usr/lib/firefox-esr/defaults/pref
install -m 644 "$HERE/config/kitchen-fullscreen.js" /usr/lib/firefox-esr/defaults/pref/kitchen-fullscreen.js
install -m 644 "$HERE/config/kitchen.cfg" /usr/lib/firefox-esr/kitchen.cfg
# Keep SSH enabled and ensure keys exist. Keys are generated for this image/host only.
ssh-keygen -A
update-rc.d ssh defaults
update-rc.d ssh enable
# The separate server and compositor start via init; no service start in chroot.
if [[ $MODE == live ]]; then
    echo 'Configuration saved. No reboot requested. Cold boot when ready.'
    echo 'Existing browser/session stays active until it is closed or the HMI is power-cycled.'
else
    echo 'Image userspace configuration complete.'
fi
