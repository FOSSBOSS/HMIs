#!/bin/bash
# Build a clean bootable image from a known-good Kitchen Armor v0.3+ SD boot prefix.
# Does NOT write to any physical block device.
set -euo pipefail
HERE=$(cd -- "$(dirname -- "$0")/.." && pwd)
if [[ $# -lt 3 || $# -gt 4 ]]; then
    echo "Usage: sudo $0 BOOT-PREFIX.img NEW-OUTPUT.img SKETCHYSCORE-SITE-DIR [SIZE_GiB=7]" >&2; exit 2
fi
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
BOOT=$(realpath "$1"); OUT=$(realpath -m "$2"); SITE=$(realpath "$3"); SIZE=${4:-7}
[[ -f $BOOT && $(stat -c %s "$BOOT") == 96468992 ]] || { echo 'Expected a 92 MiB exported boot prefix.' >&2; exit 1; }
[[ ! -e $OUT && ! -L $OUT ]] || { echo 'Output already exists; refusing to overwrite.' >&2; exit 1; }
[[ -f $SITE/index.html && -f $SITE/score.js ]] || { echo 'Missing site files.' >&2; exit 1; }
[[ $SIZE =~ ^[0-9]+$ && $SIZE -ge 5 && $SIZE -le 128 ]] || { echo 'Size must be 5–128 GiB.' >&2; exit 1; }
for cmd in debootstrap sfdisk losetup mkfs.ext4 blkid mount umount python3 rsync sha256sum dd chroot cmp; do
    command -v "$cmd" >/dev/null || { echo "Missing host dependency: $cmd" >&2; exit 1; }
done
if [[ -f $BOOT.sha256 ]]; then (cd "$(dirname "$BOOT")" && sha256sum -c "$(basename "$BOOT").sha256"); fi
python3 - "$BOOT" <<'PY'
import struct,sys
with open(sys.argv[1],'rb') as f:
    m=f.read(512)
    assert m[510:512]==b'\x55\xaa' and struct.unpack_from('<I',m,454)[0]==524288, 'Unexpected MBR layout'
    f.seek(60*1024*1024)
    assert f.read(4)==b'KRNL', 'Missing known Rockchip boot header'
PY
HOSTARCH=$(uname -m)
if [[ $HOSTARCH != aarch64 ]]; then
    command -v qemu-aarch64-static >/dev/null || { echo 'Install qemu-user-static and binfmt-support.' >&2; exit 1; }
    [[ -r /proc/sys/fs/binfmt_misc/qemu-aarch64 ]] && grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 || { echo 'Enable qemu-aarch64 binfmt first.' >&2; exit 1; }
fi
mkdir -p "$(dirname "$OUT")"
# Exclusive creation, then sparse allocation. Build in a regular file only.
(set -o noclobber; : > "$OUT")
truncate -s "${SIZE}G" "$OUT"
MNT=$(mktemp -d)
LOOP=''
SUCCESS=0
cleanup() {
    local rc=$?
    trap - EXIT
    set +e
    if mountpoint -q "$MNT"; then
        umount -R "$MNT" || { echo "Unmount failed: $MNT; clean it up manually before using image." >&2; rc=1; }
    fi
    if [[ -n $LOOP ]]; then losetup -d "$LOOP" || rc=1; fi
    rmdir "$MNT" 2>/dev/null || true
    if [[ $SUCCESS != 1 || $rc != 0 ]]; then echo "Build incomplete; do not flash $OUT" >&2; fi
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# Copy the vendor boot assets including the old MBR. Replace only its partition table.
dd if="$BOOT" of="$OUT" bs=1M conv=notrunc status=progress
printf 'label: dos\nunit: sectors\n\nstart=524288, type=83\n' | sfdisk --wipe never --wipe-partitions never "$OUT"
# Verify that the boot payload after sector zero is byte-identical.
cmp -i 512:512 -n $((92*1024*1024-512)) "$BOOT" "$OUT"
python3 - "$OUT" <<'PY'
import struct,sys
with open(sys.argv[1],'rb') as f:
    m=f.read(512)
    assert m[510:512]==b'\x55\xaa' and struct.unpack_from('<I',m,454)[0]==524288, 'Partition starts at wrong offset'
PY
LOOP=$(losetup --find --show --partscan "$OUT")
PART=${LOOP}p1
for i in {1..20}; do [[ -b $PART ]] && break; sleep 1; done
[[ -b $PART ]] || { echo 'Loop partition did not appear.' >&2; exit 1; }
# Disable modern ext4 features not supported by the original 4.4 kernel.
mkfs.ext4 -F -L kitchen-root -O '^metadata_csum_seed,^orphan_file,^64bit' "$PART"
UUID=$(blkid -s UUID -o value "$PART")
mount "$PART" "$MNT"
# Same Debian release and architecture as the working system.
debootstrap --arch=arm64 --foreign --variant=minbase \
    --include=sysvinit-core,iproute2,ifupdown,ca-certificates,procps \
    --exclude=systemd-sysv bookworm "$MNT" https://deb.debian.org/debian
if [[ $HOSTARCH != aarch64 ]]; then install -m 755 "$(command -v qemu-aarch64-static)" "$MNT/usr/bin/qemu-aarch64-static"; fi
# Do not start target services on the build host.
printf '#!/bin/sh\nexit 101\n' > "$MNT/usr/sbin/policy-rc.d"
chmod 755 "$MNT/usr/sbin/policy-rc.d"
mount --rbind /dev "$MNT/dev"
mount --make-rslave "$MNT/dev"
mount -t proc proc "$MNT/proc"
mount -t sysfs -o ro sysfs "$MNT/sys"
chroot "$MNT" /bin/bash -c 'test "$(dpkg --print-architecture)" = arm64'
chroot "$MNT" /debootstrap/debootstrap --second-stage
# Use host DNS while building; installed Debian will use DHCP after boot.
rm -f "$MNT/etc/resolv.conf"
cp -L /etc/resolv.conf "$MNT/etc/resolv.conf"
cat > "$MNT/etc/apt/sources.list" <<'CFG'
deb https://deb.debian.org/debian bookworm main
deb https://deb.debian.org/debian bookworm-updates main
deb https://deb.debian.org/debian-security bookworm-security main
CFG
printf 'UUID=%s / ext4 defaults,noatime 0 0\n' "$UUID" > "$MNT/etc/fstab"
# Build without copying a previous user's root filesystem or credentials.
install -d "$MNT/tmp/kitchen-installer" "$MNT/tmp/kitchen-site"
cp -a "$HERE/install.sh" "$HERE/config" "$MNT/tmp/kitchen-installer/"
rsync -a --exclude='.git' "$SITE/" "$MNT/tmp/kitchen-site/"
args=(--image --site /tmp/kitchen-site --hostname "${KITCHEN_HOSTNAME:-kitchen-linux}")
if [[ -n ${KITCHEN_ADMIN_KEY:-} ]]; then
    install -m 644 "$KITCHEN_ADMIN_KEY" "$MNT/tmp/kitchen-admin.pub"
    args+=(--admin-key /tmp/kitchen-admin.pub)
fi
chroot "$MNT" /bin/bash /tmp/kitchen-installer/install.sh "${args[@]}"
chroot "$MNT" apt-get clean
chroot "$MNT" dpkg --audit
# Remove build-only artifacts. Preserve unique keys generated for this individual build.
rm -rf "$MNT/tmp/kitchen-installer" "$MNT/tmp/kitchen-site"
rm -f "$MNT/tmp/kitchen-admin.pub" "$MNT/usr/sbin/policy-rc.d" "$MNT/usr/bin/qemu-aarch64-static"
printf '# DHCP will populate this file on first boot.\n' > "$MNT/etc/resolv.conf"
# Avoid build-host identifiers in the target's runtime identity.
if [[ -f $MNT/etc/machine-id ]]; then : > "$MNT/etc/machine-id"; fi
rm -f "$MNT/var/lib/dbus/machine-id"
# Generate an ID once per build (no systemd on the target).
python3 - "$MNT/etc/machine-id" <<'PY'
import secrets,sys
with open(sys.argv[1],'w') as f: f.write(secrets.token_hex(16)+'\n')
PY
ln -s /etc/machine-id "$MNT/var/lib/dbus/machine-id"
sync
umount -R "$MNT"
losetup -d "$LOOP"
LOOP=''
# Confirm filesystem operations did not overwrite any boot bytes.
cmp -i 512:512 -n $((92*1024*1024-512)) "$BOOT" "$OUT"
(cd "$(dirname "$OUT")"; sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256")
SUCCESS=1
echo "Image built: $OUT"
echo 'Cold-boot test required on a spare SD card. Build a unique image for each device.'
