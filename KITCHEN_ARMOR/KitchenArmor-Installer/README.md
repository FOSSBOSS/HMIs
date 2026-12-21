# Kitchen Armor → Debian / SketchyScore

Reproducible installation kit for the 22-inch Kitchen Armor KA22PCAPAIO3,
RK3399_DOUBLELINE_V2.1 (DE-PCB00176), 4 GB LPDDR4. The reference installation
uses the original Rockchip bootloader, kernel 4.4.126 and device tree, Debian 12
Bookworm ARM64 with SysVinit, Weston 10.x software rendering, RT5640 audio,
Firefox ESR, and a local copy of SketchyScore.

**Release status:** v1.0 installer candidate, reconstructed from the working
hardware session on December 20, 2026. The installed system's core functions
were demonstrated on the original HMI; the scripts in this kit have not been
executed end-to-end on hardware. The matching vendor boot prefix is required
and is not included. Warm reboot remains unresolved; use a cold boot for
validation. No claim is made that other RK3399 board revisions will work.

## Quick start: build a fresh SD image

A Linux build PC (Debian/Ubuntu, x86_64 or ARM64), Internet for Debian packages,
a spare 8 GB or larger microSD card (7 GiB image by default), and a known-good
Kitchen Armor boot prefix are required. Allow substantial free space for the
image and packages. Use a 16 GB card if possible; check the actual byte size.
No eMMC writes, MaskROM operations, or kernel rebuilds are performed here.

### 1. Developer: export the reusable boot prefix once

From your **working SD clone** (the complete disk image you just made):

```bash
./scripts/export-boot.sh /path/to/working-debian-sd.img \
    boot-assets/kitchen-boot-prefix.img
```

The recipient needs the resulting `.img` and `.img.sha256`, subject to firmware
redistribution rights. See [boot-assets/README.md](boot-assets/README.md).
Do not publish your full personal clone. The boot prefix alone does not
include a Debian filesystem, and an unmodified stock Android prefix is not
sufficient. If the developer supplies a verified prefix, recipients skip this
step. If they have neither a matching prefix nor the original v0.3 builder,
they cannot bootstrap a stock HMI with this kit alone.

### 2. Install build dependencies and obtain SketchyScore

On a Debian 12 build host or another compatible Linux system:

```bash
sudo apt-get update
sudo apt-get install debootstrap qemu-user-static binfmt-support \
    util-linux fdisk e2fsprogs coreutils python3 git rsync ca-certificates
```

On x86_64, confirm AArch64 emulation is enabled:

```bash
sudo update-binfmts --enable qemu-aarch64
cat /proc/sys/fs/binfmt_misc/qemu-aarch64
```

On native ARM64, QEMU/binfmt are unnecessary. Use a real Linux host with loop
and mount access, not an unprivileged container. For hosts that use
systemd-binfmt rather than update-binfmts, ensure the qemu-aarch64 entry exists
and is enabled. Debian package availability and Firefox compatibility can
change; this recipe targets Bookworm, not the newest Debian release.

```bash
git clone https://github.com/FOSSBOSS/fossboss.github.io.git SketchyScore
# Or use an existing downloaded/unzipped copy containing index.html and score.js.
# For a release, check out an explicitly tested commit before building.
git -C SketchyScore rev-parse HEAD
```

### 3. Build the image (no physical disk writes)

```bash
sudo ./scripts/build-image.sh boot-assets/kitchen-boot-prefix.img \
    kitchen-armor-debian.img SketchyScore 7
```

The builder creates a regular image file, creates the root partition at 256
MiB, bootstraps ARM64 Bookworm, installs the application and system files, and
prompts for an `admin` password. There is no shared default password. To add an
SSH public key and disable SSH password authentication (the password is still
used for sudo), set the optional environment variable:

```bash
sudo KITCHEN_ADMIN_KEY="$HOME/.ssh/id_ed25519.pub" \
    KITCHEN_HOSTNAME=kitchen-linux \
    ./scripts/build-image.sh boot-assets/kitchen-boot-prefix.img \
    kitchen-armor-debian.img SketchyScore 7
```

The image and SHA-256 file are generated together. The image is sparse on the
host until written to a card. Build a separate image for each recipient/device:
SSH host keys, machine identity and admin credentials are generated per build.
Do not distribute a built image containing your password or authorized keys.
If an image build fails, inspect the output and do not flash the incomplete
image. Use a new output name or deliberately remove the failed file after
ensuring any associated mounts/loop devices have been cleaned up.

### 4. Flash a spare SD card

Identify the card, unmount its partitions, and replace `/dev/sdX` with the whole
card device. **This erases the selected disk.** Never select the build PC's
system disk or the HMI's eMMC.

```bash
lsblk -o NAME,SIZE,MODEL,TRAN,RM,MOUNTPOINTS
sudo ./scripts/flash-image.sh kitchen-armor-debian.img /dev/sdX
```

The flash tool requires a matching checksum, checks that the target is a whole
removable/USB disk with sufficient capacity, refuses mounted/stacked disks,
requires you to type the exact erase confirmation, and verifies readback.
It cannot identify which removable disk you intend to erase; check the model
and capacity yourself. A USB reader may present its card as `/dev/sdX`.

### 5. Boot and test

Power off the HMI, insert the new SD, and power on. This exact board was shown
to boot the custom SD while retaining factory Android on eMMC. No special
bootloader jumper is required for the already working SD method. Board
revisions may differ. Weston starts, the local web server listens on loopback
port 8000, audio initializes, and Firefox enters fullscreen after a short delay.
Touch Play in SketchyScore to start Web Audio. F11 exits fullscreen; Alt+F4
closes Firefox to the Weston desktop. The browser does not automatically
respawn after closing it. Reopen it via the manual command below.

Ethernet defaults to DHCP on `eth0`. Find the address in your router's DHCP
lease table or try `kitchen-linux.local` if mDNS works on your network:

```bash
ssh admin@kitchen-linux.local
# or ssh admin@<DHCP address>
sudo kitchen-diagnostics
```

Do not assume that the address from the reference HMI will be assigned to yours.
If the clock is incorrect, set it from a trusted Linux PC after connecting:

```bash
ssh -t admin@HMI_ADDRESS "sudo date -s '@$(date +%s)' && sudo hwclock --systohc --utc"
```

Complete [docs/VALIDATION.md](docs/VALIDATION.md) before calling an image a
working release. If it fails to boot, power off, remove the SD, and return to
factory Android (as demonstrated on the original unit). Do not flash eMMC to
try to fix a failed SD installation.

## Alternative: configure an already booted Debian HMI

Copy this kit and the SketchyScore directory to an HMI already booting the
matching Debian 12 ARM64 rootfs on `/dev/mmcblk0p1` under vendor kernel 4.4.126:

```bash
sudo ./install.sh --site /home/admin/SketchyScore
```

Optional: `--admin-key /path/to/public.key`, `--hostname kitchen-linux`.
This modifies the existing Debian configuration, including SysVinit, accounts,
Firefox AutoConfig and the app files. It preserves existing passwords and the
live network interface configuration. It is not an Android-to-Debian installer
by itself. It does not reboot, resize partitions or write raw boot sectors.
On a fresh live system the Android network group changes may require a fresh
`sudo -i` shell before APT works; the installer checks this condition.

## Everyday commands

| Command | Purpose |
|---|---|
| `volume.sh 10%` | Set analog output volume now (does not change next boot default). |
| `sudo vim /etc/default/kitchen-armor` | Set `VOLUME=20%` or preferred boot volume. |
| `sudo kitchen-browser` | Open Firefox in the prepared kiosk environment. |
| `sudo kitchen-diagnostics` | Check display, services, audio and logs. |
| `sudo alsactl store 0` | Save hardware mixer state, not PulseAudio volume. |
| `sudo kitchen-audio --reset` | Reapply the verified codec route if it is lost. Close browser first. |
| `sudo touch /etc/kitchen-no-kiosk` | Skip automatic browser and kiosk audio setup next boot. |
| `sudo rm -f /etc/kitchen-no-kiosk` | Re-enable application startup next boot. |
| `sudo /usr/local/bin/kitchen-kiosk` | Run the kiosk startup after Weston and HTTP server are active. |

To update SketchyScore, use a reviewed checkout and copy it into `/opt/sketchyscore/`:

```bash
sudo rsync -a --exclude='.git' SketchyScore/ /opt/sketchyscore/
```

The server remains local to the device. The installer does not change the
SketchyScore source. It uses the site's local files; features that fetch external
URLs can still require a network. Do not expose the Python development server
to the public Internet. To disable delayed fullscreen temporarily, move
`/usr/lib/firefox-esr/defaults/pref/kitchen-fullscreen.js` out of the `pref`
directory and restart Firefox. Keep the `.cfg` file for re-enabling it later.

## What is not fixed

- Warm `sudo reboot` can leave the HMI down. A physical cold boot works on the
  reference unit. Save work, shut down cleanly when possible, then power cycle.
  Do not bypass filesystem safety. SD voltage switching is a hypothesis only.
- GPU acceleration is not working; Weston and Firefox use software rendering.
- The USB diagnostic gadget may enumerate without a functioning Linux getty.
  SSH is the supported administrative interface. The boot prefix may include
  an intentionally privileged recovery shell. See the security notes.
- Fresh install behavior, exact package versions and a new SD build have not
  yet been verified on hardware. Check compatibility before publishing binaries.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md),
[docs/VALIDATION.md](docs/VALIDATION.md), and [AGENTS.md](AGENTS.md).
