# Kitchen Armor Linux — AGENTS.md

Project handoff and working instructions for humans and coding agents.
Last verified session: 2026-12-19, approximately 01:05 EST.

## 1. Goal and current stopping point

Convert a Kitchen Armor 22-inch Android touchscreen AIO (KA22PCAPAIO3 / KA-22PCAPAIO3, RK3399) into a standalone ARM64 Linux HMI suitable for `myhmi`. Ultimately we want a maintainable Linux installation with working touchscreen, display, networking, and application startup. A newer kernel and internal eMMC installation are optional later work, not prerequisites for the current phase.

**We have already successfully booted our own Linux from SD, proven native graphics and touchscreen input, added persistent ext4 storage, and installed Debian 12 ARM64. Debian works natively in a chroot on the actual HMI. Do not restart the board identification or generic Armbian experiments.**

At the end of the last session, the HMI was running the known-good v0.1 BusyBox initramfs, with `/dev/mmcblk0p1` mounted at `/mnt/rootfs` and an interactive Debian root shell entered with `chroot /mnt/rootfs /bin/bash`. The last verified output was:

```text
root@kitchen-linux:/# cat /etc/os-release
PRETTY_NAME="Debian GNU/Linux 12 (bookworm)"
root@kitchen-linux:/# uname -a
Linux kitchen-linux 4.4.126 #2 SMP PREEMPT Tue May 11 18:33:27 CST 2021 aarch64 GNU/Linux
root@kitchen-linux:/# dpkg --print-architecture
arm64
root@kitchen-linux:/# ls --version
ls (GNU coreutils) 9.1
```

The next objective is Debian as PID 1 via `switch_root` (SysVinit), with a working USB console, then SSH and a graphical environment. **No v0.2 Debian boot has been demonstrated.** A previous assistant response proposed configuration and a `build-debian-initramfs.sh` generator; the user stopped before reporting any of those steps. Check actual files and state before assuming they were executed.

## 2. Working rules

- Prefer small, reversible, tested changes and practical Linux CLI commands. Do not repeatedly ask for information already recorded here.
- Keep the known-good v0.1 image and original eMMC backup unchanged. Make versioned copies for experiments.
- SD first; do not write the internal eMMC, unlock Fastboot, erase partitions, or change the factory bootloader without the user's explicit decision. The factory system is the recovery baseline.
- Always re-identify host block devices before a write. `/dev/sdb` is historical, not a permanent identity. Host `/dev/sda` is a 9.1 TiB WD data disk; the NVMe device contains the running OS. Never target them.
- Use exact commands and specify whether they run on the development PC, in BusyBox/Picocom, or in the Debian chroot. Use `&&`/error checks for dependent operations. Provide complete scripts when a file is required; don't assume the user created a script simply because it appeared in a previous chat.
- Distinguish verified results from proposed changes. Do not claim a tool, command or hardware feature was tested unless there is actual output.
- No physical UART was available during the session. USB CDC ACM and Ethernet are working diagnostic paths. Do not require UART to proceed with routine development.
- The SD card is old/untrusted (previously used in a 3D printer). It has passed basic write/read tests but not a full reliability test. Replace with reliable media before production use.
- Do not commit the 31 GB eMMC dump, Android userdata, device credentials, Wi-Fi secrets, private serial numbers, generated disk images, or proprietary firmware binaries to a public GitHub repo. Commit scripts, documentation and appropriate redistributable source; record hashes and local paths for private binaries. Review logs/device trees and redistribution rights before publishing them. Use local ignored directories for backups and extracted firmware.

## 3. Verified milestones

| Milestone | Status |
| --- | --- |
| Full original eMMC user-area backup and independent byte comparison | PASS |
| Factory Android boots with SD removed (tested before successful custom SD boot) | PASS |
| Factory kernel, resource/DTB, miniloader, U-Boot, trust extraction | PASS |
| Rockchip KRNL/PARM checksum algorithm validated on 3 factory images | PASS |
| Static ARM64 BusyBox runs under factory Android kernel | PASS |
| Factory-based SD boot into custom Linux (v0.1) | PASS |
| Native root shell (uid=0 gid=0) | PASS |
| Gigabit Ethernet, 192.168.77.2 | PASS |
| USB CDC ACM diagnostic gadget | PASS |
| LCD native DRM/KMS RGB test pattern | PASS |
| Physical backlight brightness control | PASS |
| Touchscreen evdev press, movement, release | PASS |
| MBR addition without damage to original boot region | PASS |
| ext4 partition mount, write, unmount/remount, read | PASS |
| Debian 12 ARM64 bootstrap and native chroot execution | PASS |
| Debian PID 1 / automatic switch_root | NOT TESTED |
| Proper serial controlling TTY / Ctrl+C | NOT FIXED |
| SSH, package updates on HMI, graphical desktop, myhmi | PENDING |
| Touchscreen coordinate calibration / multiple simultaneous contacts | PENDING |
| GPU acceleration, Wi-Fi, Bluetooth, audio, internal serial functions | NOT TESTED |
| Post-experiment full eMMC integrity comparison | NOT DONE |

## 4. Hardware and current software

- RK3399, ARM64, 6 CPU cores, approximately 4 GB RAM (3828 MiB reported available to kernel). Factory DTB identifies `Rockchip RK3399 Evaluation Board v3 (Android) LPDDR4`; this is a reference-design description, not proof of a specific commercial board model.
- Original Android 7.1.2; kernel `4.4.126 #2 SMP PREEMPT Tue May 11 18:33:27 CST 2021`, aarch64. Original U-Boot `2014.10-RK3399-06 (May 11 2021 - 18:54:58)`, `bootcmd=bootrk`, `bootdelay=0`.
- Display: `/dev/dri/card0`, `/dev/dri/renderD128`, `/dev/fb0`, connector `card0-DSI-1` connected, `1920x1080p60`, 32 bpp, stride 7680 bytes. HDMI connector exists, not tested. Backlight `/sys/class/backlight/backlight/brightness`, range 0–255, default observed 200.
- Active VOP `ff8f0000.vop`, DSI `ff960000.dsi`; DRM summary reported win0-0 active, XR24 little-endian, pitch 7680, offset 8298550 with boot logo. Other VOP `ff900000.vop` disabled in the test. Physical display bridge details still require verification from real DTS.
- Touch: ILITEK ILITEK-TP USB VID:PID `222a:0001`, `/dev/input/event2` in current boot; input index can change. Valid EV_ABS and EV_KEY events including ABS_MT_TRACKING_ID, ABS_MT_POSITION_X/Y, ABS_X/Y, BTN_TOUCH and SYN_REPORT. Coordinates are raw device units, not pixels. Use EVIOCGABS or evtest to discover ranges; no calibration assumptions.
- Ethernet: external PHY, 1 Gbps verified; target `eth0`, host `enp2s0` (historical), target 192.168.77.2/24, host 192.168.77.1/24. HMI MAC changed between Android and Linux boots; do not depend on its current MAC. v0.1 has no default route or DNS setup.
- Four onboard CDC ACM ports `/dev/ttyACM0`–`3` (USB device `04e2:1414` in original logs), purposes unverified. The HMI's **diagnostic gadget** is `/dev/ttyGS0` on HMI, `/dev/ttyACM0` on the PC; do not confuse host and target device nodes.
- AP6256 wireless module identified in Android logs; firmware `fw_bcm43456c5_ag.bin`, `nvram_ap6256.txt`, `clm_bcmdhd.blob`. Linux operation untested. Preserve original firmware privately if needed.
- Possible UART2 at `0xff1a0000`, kernel console `ttyFIQ0`; physical pinout, voltage, baud rate not verified.

### Kernel limitations (confirmed from /proc/config.gz)

| Enabled | Disabled / limitation |
| --- | --- |
| EXT4_FS, MSDOS_PARTITION, EFI_PARTITION | EXT4_FS_POSIX_ACL, EXT4_ENCRYPTION |
| DEVTMPFS, UNIX98_PTYS | DEVTMPFS_MOUNT, VT |
| BLK_DEV_INITRD, RD_GZIP, BLK_DEV_LOOP | KEXEC, OVERLAY_FS |
| DRM_ROCKCHIP, HID_MULTITOUCH | GPU acceleration is not proven merely by render node |
| USB_DWC3, USB_GADGET, USB_LIBCOMPOSITE, USB_CONFIGFS, USB_CONFIGFS_ACM | No ADB in custom initramfs, by design |
| CGROUPS, CPUACCT, CPU, CPUSET, FREEZER, MEMORY (runtime) | CGROUP_PIDS, CGROUP_DEVICE |
| NAMESPACES, NET_NS | USER_NS, PID_NS, UTS_NS |
| EPOLL, SIGNALFD, TIMERFD, INOTIFY_USER, SECCOMP | FHANDLE |

`/proc/filesystems` includes ext2/3/4, vfat, f2fs, fuse, cifs, cgroup and cgroup2. The presence of cgroup2 does not imply all modern controllers work. Use SysVinit initially: systemd, normal Xorg VT handling, containers, browser sandboxes and modern service isolation may have problems on this Android kernel. Native Debian executable compatibility is proven, full distro startup is not. Debian 12 was chosen over Bullseye for longer support and its demonstrated ability to execute on the board; check package-specific kernel requirements before adding a desktop.

## 5. Development PC and local file map

Host used in latest session: `l@cker`, Linux Mint based on Ubuntu Noble 24.04, AMD64. Project working directory `~/Full_Kitchen`. No GitHub URL or final repository layout was established; adapt paths when relocating scripts.

```text
~/Full_Kitchen/
├── backup/
│   ├── kitchen-armor-full.img          # PRIVATE factory eMMC user area
│   ├── kitchen-linux-v01.img          # known-good 156 MiB SD boot image
│   ├── kitchen-linux-v01.img.sha256    # instructed to create; verify presence
│   └── extracted/
│       ├── idb-region.img              # original sector 64 to 4 MiB
│       ├── parameter.img              # original PARM, 4 MiB region
│       ├── uboot.img                  # original LOADER, 4 MiB
│       ├── trust.img                  # original BL3X, 4 MiB
│       ├── resource.img               # original RSCE, 16 MiB
│       ├── kernel.img                 # original KRNL, 24 MiB region
│       ├── boot.img                   # original KRNL ramdisk, 32 MiB region
│       ├── Image                      # unwrapped original ARM64 kernel
│       ├── initramfs.cpio.gz           # unwrapped original Android ramdisk
│       ├── resource.img-00000800.dtb   # extracted real DTB (historical path)
│       ├── rkcrc.py                   # working checksum verifier/packer
│       ├── custom-initramfs.cpio.gz    # known-good v0.1 gzip cpio
│       └── custom-boot.img             # known-good v0.1 KRNL-wrapped ramdisk
├── hardware/                          # Android logs, config, extracted DTB/DTS
├── linux/
│   ├── busybox                        # working static ARM64 BusyBox
│   ├── busybox-package/               # extracted Debian package
│   ├── build-initramfs.sh              # working v0.1 builder
│   ├── initramfs/                     # v0.1 build tree
│   ├── kms-test.c                     # working direct DRM ioctl C program
│   └── kms-test                       # compiled static ARM64 test
└── rkbin/                             # Rockchip loader tools (local checkout)
```

Check actual local filenames before depending on them. The earlier ADB export named `kitchen-armor.dtb` was **not a DTB**: the uploaded 58-byte file is a permission-denied text message. The real DTB was extracted later from `resource.img` at offset `0x800` (reported 78777 bytes); a local copy may be in `hardware/`. Confirm with `file`, `dtc` or the FDT magic `d0 0d fe ed`.

Host packages successfully installed: `gcc-aarch64-linux-gnu`, `libc6-dev-arm64-cross`, `libdrm-dev`, `debootstrap`, `qemu-user-static`, `binfmt-support`, `debian-archive-keyring`. The host APT has foreign architectures including armhf and i386 (Wine). Standard Ubuntu mirrors do not serve armhf indexes. Do not remove architectures or Wine to work around this. Working temporary config `/tmp/apt-amd64.conf` (may disappear on reboot):

```text
#clear APT::Architectures;
APT::Architecture "amd64";
APT::Architectures {
    "amd64";
    "i386";
};
```

Use `sudo apt-get -c /tmp/apt-amd64.conf update` and `sudo apt-get -c /tmp/apt-amd64.conf --no-remove install ...` if needed. If stale package URLs produce 404s, refresh indexes rather than hardcoding obsolete package versions. Do not perform a full OS upgrade for this project.

## 6. Original eMMC backup and recovery

Original eMMC: `/dev/mmcblk1` on target, 61071360 sectors, 31268536320 bytes. The original user-area image was independently read twice and compared; full matching read and beginning/end checks were reported. SHA-256:

```text
5ca5326d9a64a49c00e7e932a87c0635ab8486e504770b2e8eecaf95b2b87aa0  kitchen-armor-full.img
```

This is a backup of the **user area only**, not hardware boot0/boot1 or RPMB. Userdata was encrypted. Actual restoration has not been tested. Do not call it a guaranteed complete recovery of all device state. Protect the backup with `chmod a-w` and verify its hash before using it. No full post-SD-boot comparison against the current eMMC has been performed. No intentional internal eMMC writes were made by our custom Linux scripts.

RockUSB procedure previously used with Android running and SD removed:

```bash
adb reboot bootloader
sudo rkdeveloptool list
sudo rkdeveloptool reboot-maskrom
# From the local rkbin checkout, generate the temporary loader if needed:
./tools/boot_merger RKBOOT/RK3399MINIALL.ini
sudo rkdeveloptool boot rk3399_loader_v1.30.130.bin
sudo rkdeveloptool read-flash-info
```

The temporary RAM loader was used to read the physical eMMC user area. The legacy factory RockUSB loader exposed offsets shifted by +4 MiB versus physical storage, and when SD was inserted could access SD instead of eMMC. **Never infer a flash target or offset from a RockUSB connection alone.** Inspect capacity and mode before any operation. The `rkdeveloptool` installed on this host uses `boot`, `read`, `read-flash-info`, `list`, etc.; check its help for exact syntax before using it. No restore/write procedure is approved or tested yet.

Fastboot was accessible via `adb reboot fastboot`, USB ID `2207:0006`, `fastboot getvar unlocked` reported `no`, secure `yes`. `fastboot stage fastboot-test.bin` rejected even 4 KiB with `device is locked`. Do not unlock as a workaround (possible userdata wipe). Fastboot `secure` status alone does not establish SoC secure-boot fuse state.

## 7. Working Rockchip image format and physical layout

This board boots a legacy Rockchip layout rather than a conventional U-Boot distro image. The original parameter offsets are **physical offsets minus 4 MiB**. Example: parameter boot offset `0x1c000` sectors = 56 MiB logical = 60 MiB physical. Use physical offsets for host `dd` to raw SD.

| Physical region | Contents | Header |
| --- | --- | --- |
| Sector 0 (0–511 bytes) | Originally all zero; now MBR on the SD card | 55 aa signature on partitioned SD |
| 32 KiB (sector 64) through 4 MiB | Factory IDB/miniloader | encrypted Rockchip header |
| 4–8 MiB | Factory parameter copies (512 KiB spacing) | PARM |
| 8–12 MiB | Factory U-Boot copies | LOADER |
| 12–16 MiB | Factory trusted firmware | BL3X |
| 16–20 MiB | misc, zeroed on our SD | zero |
| 20–36 MiB | Factory resources, splash, DTB | RSCE |
| 36–60 MiB | Factory ARM64 Linux kernel | KRNL |
| 60–92 MiB | Our initramfs | KRNL |
| 92–156 MiB | Recovery region, left zero in v0.1 | zero |
| 156–256 MiB | Reserved; not part of v0.1 image | unspecified |
| 256 MiB onward | Persistent ext4 SD root partition | ext4 |

Original misc contained recovery/wipe-related strings (`boot-recovery`, `--wipe_all`); do not copy it into custom SD images. Our working image excludes Android system/userdata/recovery. The original parameter still describes the Android partition scheme; the SD's MBR and ext4 partition work despite that. The HMI kernel exposed the SD as mmcblk0 with an MBR partition and the original eMMC as mmcblk1 with Android partitions.

### KRNL / PARM wrapper

```text
4 bytes magic (KRNL or PARM)
4 bytes little-endian unsigned payload length
payload bytes
4 bytes little-endian Rockchip CRC of payload
(optional region padding)
```

CRC is non-reflected MSB-first polynomial `0x04C10DB7`, initial 0, no final XOR. Do NOT use ordinary zlib CRC32 or standard MPEG-2 polynomial. Equivalent implementation (existing `rkcrc.py` uses a lookup table):

```python
def rkcrc(data):
    crc = 0
    for b in data:
        crc ^= b << 24
        for _ in range(8):
            crc = ((crc << 1) ^ (0x04C10DB7 if crc & 0x80000000 else 0)) & 0xffffffff
    return crc
```

Verified factory payloads:

| Image | Bytes | CRC |
| --- | ---: | --- |
| kernel.img | 19492872 | 0x0c57df09 |
| boot.img | 1969920 | 0xb12c0ae3 |
| parameter.img | 909 | 0xc9a372f5 |
| custom-boot.img (v0.1 payload) | 948844 | 0xcd3996a3 |

```bash
cd ~/Full_Kitchen/backup/extracted
./rkcrc.py verify kernel.img boot.img parameter.img custom-boot.img
./rkcrc.py pack some-initramfs.cpio.gz some-boot.img
```

### Known-good SD image v0.1

Created from the original first 60 MiB, extended to 156 MiB, with misc cleared, custom ramdisk inserted at 60 MiB and byte `01` at physical offset `64*512+616` (33384). The same flag was used in unsuccessful hybrid experiments, but the complete factory-based combination **has actually booted**. Do not assume this byte is a universally safe SD flag for other Rockchip boards or that we have isolated its necessity. Preserve the verified image instead of experimenting with it again.

```text
163577856 bytes
e6af7a0335b3a35ba05459e5e4296d1760f9c04afe74a226703a28db546a9145  kitchen-linux-v01.img
```

The hash is for the original image file with zero sector 0, **not** the current SD after adding MBR and Debian. `cmp -i 512 -n $((163577856-512)) kitchen-linux-v01.img /dev/sdb` passed immediately after MBR creation, before installing Debian. Rootfs starts beyond the compared region. Keep that image read-only and retain a separate backup of the current MBR.

## 8. Current SD partition (verified on PC and HMI)

| Attribute | Value |
| --- | --- |
| Card capacity | 63864569856 bytes / 124735488 sectors / 59.48 GiB |
| Host device at last identification | `/dev/sdb` USB Storage Device |
| HMI device | `/dev/mmcblk0` |
| Partition table | DOS/MBR, disk identifier `0xa4f094e3` |
| Root partition | host `/dev/sdb1`, HMI `/dev/mmcblk0p1` |
| Start LBA | 524288 (256 MiB) |
| End LBA | 124735487 |
| Length | 124211200 sectors |
| Partition type | 83 Linux |
| Filesystem label | kitchen-root |
| UUID | 1e68f298-54e3-41a4-9cf2-3b121425de01 |
| PARTUUID | a4f094e3-01 |
| Filesystem | ext4, 4096-byte blocks |
| Free before Debian | 55 GiB (df reported 58.0G total) |

Partition creation (already completed; **do not rerun** on populated SD):

```bash
printf 'label: dos\nunit: sectors\n\nstart=524288, type=83\n' |
    sudo sfdisk --wipe never --wipe-partitions never "$SD"
sudo mkfs.ext4 -L kitchen-root -O ^orphan_file,^metadata_csum_seed "${SD}1"
```

Filesystem mounted and `test.txt` containing `Kitchen Linux v0.2` survived unmount/remount. Debian was then bootstrapped onto it. Formatting again destroys that installation.

For recovery, restoring **only the 32 MiB boot region** from the verified image preserves MBR and Debian. This has not yet been necessary/tested, but offsets and region size are established. With HMI powered off and SD inserted in PC, all SD filesystems unmounted, and only after verifying the target identity/capacity and image hash:

```bash
cd ~/Full_Kitchen/backup
# Set SD only after inspecting lsblk and checking blockdev --getsize64.
# SD=/dev/sdb   # example, not a permanent assignment
sudo dd if=kitchen-linux-v01.img of="$SD" bs=1M skip=60 seek=60 count=32 conv=notrunc,fsync status=progress
sudo cmp -i 62914560 -n 33554432 kitchen-linux-v01.img "$SD"
```

If the rest of the boot region is damaged, restore bytes 512 through the end of v0.1 without touching sector 0 or the ext4 partition, after checking the same conditions. Do not blindly `dd` the entire image at offset 0: it would wipe the current MBR. If the MBR is lost, reconstruct it separately from the known geometry or saved sector, without formatting the root partition.

## 9. v0.1 runtime and diagnostics

The working v0.1 initramfs uses static Debian Bullseye BusyBox 1.30.1 (`busybox-static_1.30.1-6+b3_arm64.deb`, 1764880 bytes executable, Linux ABI 3.7.0). It mounts proc/sys/devtmpfs/tmpfs/devpts/configfs, installs BusyBox applets, sets hostname kitchen-linux, sets eth0 to 192.168.77.2/24, emits a ping to 192.168.77.1 every 5 s, and binds a CDC ACM gadget. PID 1 keeps running in a sleep loop. No persistent filesystem mounted automatically.

Gadget configuration: VID:PID `1d6b:0104`, manufacturer `Kitchen Linux`, product `Diagnostic Console`, serial `KITCHEN001`, ConfigFS `usb_gadget/kitchen`, function `acm.usb0`, `UDC` selected from `/sys/class/udc`. Host saw `ttyACM0` and ping 0% loss, average 0.658 ms. `storagemedia=sd` confirmed in `/proc/cmdline`.

```bash
# PC: set host IP if necessary, checking the actual connected interface first.
sudo ip link set enp2s0 up
sudo ip addr replace 192.168.77.1/24 dev enp2s0
ping -c 4 192.168.77.2
sudo picocom /dev/ttyACM0
```

Picocom exit is Ctrl+A then Ctrl+X. v0.1 serial shell was started with `setsid sh -i < /dev/ttyGS0 > /dev/ttyGS0 2>&1`; device redirections happened before setsid, so the session did not reliably obtain a controlling TTY. Ctrl+C failed to stop `hexdump` and Bash warned about job control. Some serial pastes had interleaved/truncated commands; enter small blocks and verify output. Avoid running indefinite foreground commands. Use `timeout 10 ...`. If the console gets stuck and no secondary login exists, sync/unmount if possible and power-cycle; after Debian is mounted writable, do not assume hard power-off is harmless.

File transfer without ADB (already successful):

```bash
# PC
cd ~/Full_Kitchen/linux
python3 -m http.server 8000 --bind 192.168.77.1
# HMI
cd /tmp
wget -O kms-test http://192.168.77.1:8000/kms-test
chmod +x kms-test
./kms-test
```

Limit HTTP server to the development interface, stop it when done, and do not serve private backup files. `/tmp` is RAM in v0.1; files disappear on reboot. Could add a second diagnostic channel in future (prefer authenticated SSH when Debian is running).

### Display test

The boot splash stays visible initially even though Linux has booted. `uboot_logo=0x02000000@0xf5c00000` was in kernel cmdline. Writes to `/dev/fb0` succeeded but did not visually change the retained logo. Backlight brightness changes worked. The working `kms-test.c` is a static C program using raw DRM ioctls: GETRESOURCES, GETCONNECTOR (DSI), GETENCODER, GETCRTC, CREATE_DUMB, MAP_DUMB, ADDFB2 (XR24) and SETCRTC. It draws red/green/blue bars, holds the display 60 s, then releases resources. **RGB bars were visible on the actual LCD.** After exit the panel became white (consistent with previous fb0 contents). Whether fb0 writes visibly worked after KMS takeover was not explicitly reported; use DRM/KMS for reliable rendering.

```bash
# PC build, no target libdrm library link required
cd ~/Full_Kitchen/linux
aarch64-linux-gnu-gcc -O2 -Wall -static -I/usr/include/libdrm kms-test.c -o kms-test
```

Useful read-only target checks:

```bash
cat /sys/class/drm/card0-DSI-1/status
cat /sys/class/drm/card0-DSI-1/modes
cat /sys/class/graphics/fb0/stride
mount -t debugfs debugfs /sys/kernel/debug  # if not already mounted
cat /sys/kernel/debug/dri/0/summary
cat /proc/bus/input/devices
timeout 10 hexdump -C /dev/input/event2
```

`/sys/kernel/debug/dri/0/state` was not present on this kernel. For future input tests, use timed reads or evtest and verify device by name rather than assuming event2. No need to repeat the basic RGB or single-finger touchscreen test unless debugging a regression.

## 10. Debian installation already completed

Debian Bookworm ARM64 minimal bootstrap was performed on PC directly onto ext4 partition using the following intended procedure. Do not repeat unless rebuilding on a fresh target filesystem.

```bash
sudo mount /dev/sdb1 /mnt/kitchen-root
sudo debootstrap --arch=arm64 --foreign --variant=minbase \
    --include=sysvinit-core,iproute2,ifupdown,ca-certificates,procps \
    --exclude=systemd-sysv bookworm /mnt/kitchen-root https://deb.debian.org/debian
sudo cp /usr/bin/qemu-aarch64-static /mnt/kitchen-root/usr/bin/
sudo chroot /mnt/kitchen-root /usr/bin/qemu-aarch64-static \
    /bin/bash /debootstrap/debootstrap --second-stage
# After verifying the package state, remove copied QEMU and unmount.
```

The final user output confirms Debian binaries run natively. The exact second-stage package audit and current `/sbin/init` target were not shown. Verify before booting Debian:

```bash
# In the HMI's Debian chroot (or enter it from BusyBox if not already there)
cat /etc/os-release
dpkg --print-architecture
dpkg --audit
dpkg-query -W sysvinit-core initscripts util-linux
ls -l /sbin/init /sbin/agetty
cat /etc/inittab
```

For more complicated chroot operations, ensure proc/sys/dev are available via temporary bind mounts, and unmount them in reverse order before removing SD. Don't run service startup scripts in an unprepared chroot; configure `policy-rc.d` during offline package provisioning if appropriate. No default gateway/DNS is configured on the HMI yet. Host-side QEMU execution does not prove a package works on the old target kernel; validate on hardware.

## 11. Resume here: Debian as PID 1 (v0.2)

**Start by checking whether the HMI still has its v0.1 console and Debian chroot and whether the following proposed files/configuration exist.** If the HMI was shut off, boot from the current SD, use Picocom, mount `/dev/mmcblk0p1` at `/mnt/rootfs`, then enter `chroot /mnt/rootfs /bin/bash`. Do not reformat or bootstrap again.

### A. Prepare Debian configuration

This is a proposed development configuration, not yet verified. In the Debian chroot, confirm `/sbin/init` is SysVinit and required packages are configured. Inspect `/etc/inittab` before editing, preserve a backup. Suggested files:

`/etc/hostname`:

```text
kitchen-linux
```

`/etc/hosts`:

```text
127.0.0.1 localhost
127.0.1.1 kitchen-linux
```

`/etc/fstab` (use UUID above for this SD, not the eMMC):

```text
UUID=1e68f298-54e3-41a4-9cf2-3b121425de01 / ext4 defaults,noatime 0 0
```

Initial `/etc/network/interfaces`:

```text
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 192.168.77.2
    netmask 255.255.255.0
```

Disable conventional tty1–tty6 getty entries in `/etc/inittab` because `CONFIG_VT` is disabled. Keep shutdown/reboot and rc entries. Add a single ttyGS0 getty for runlevels 2–5, for example:

```text
GS:2345:respawn:/sbin/agetty -L --autologin root ttyGS0 9600 vt100
```

Root autologin is for isolated physical development only. Check root account status, PAM/login policy and whether `agetty` on this gadget actually works; autologin may fail if account policy blocks it. Do not expose unauthenticated root via Ethernet or carry autologin into production. Consider a temporary explicit development rescue shell if login is unavailable. Preserve a working fallback and consider testing the TTY behavior in RAM before switching PID 1.

Use `/etc/kitchen-boot-debian` as an opt-in marker once Debian is prepared (`touch /etc/kitchen-boot-debian`). Removing it from the SD root should request BusyBox fallback in the proposed v0.2 design.

### B. Build a new initramfs without breaking v0.1

Previous response suggested deriving `linux/build-debian-initramfs.sh` from `linux/build-initramfs.sh` and using a separate tree `linux/initramfs-v02`, emitting `backup/extracted/debian-initramfs.cpio.gz` and `debian-boot.img`. These files are **not confirmed to exist**. Review/implement this carefully rather than assuming that previous generated script is tested.

Required behavior:

1. Mount proc, sysfs, devtmpfs, devpts, tmpfs; bring up Ethernet and the known-good ConfigFS ACM gadget as in v0.1.
2. Validate SD identity (`/dev/mmcblk0p1`, start LBA 524288, ideally UUID), mount ext4 at `/mnt/rootfs`, verify the opt-in marker and executable `/sbin/init`, test `chroot /mnt/rootfs /bin/true`. If any validation fails, unmount and run BusyBox diagnostics instead.
3. Before handoff, stop initramfs background tasks. In the previous proposal the network heartbeat was moved to fallback-only; do not start the old serial shell in parallel with Debian's getty.
4. Handle Ethernet ownership deliberately: if Debian ifupdown will configure eth0, remove the initramfs static address before transferring `/dev` and `/sys`, or explicitly configure ifupdown to adopt the current address. Avoid losing all diagnostic access in an unexpected error path.
5. Create required mountpoint directories in the new root, then move `/proc`, `/sys`, and `/dev` into the new root with `mount -o move`. Verify nested configfs/devpts survive and plan rollback for a failed move. Ensure `/run` is suitable for Debian boot; don't assume it is mounted by the initramfs. Consider devtmpfs/udev startup interactions with the existing USB gadget. Use `exec switch_root -c /dev/console "$NEWROOT" /sbin/init` as PID 1 only after verifying all prerequisites. Confirm BusyBox's switch_root options on the actual build.
6. Before any `switch_root`, failure must retain the existing BusyBox diagnostic path. Once PID 1 is handed off, the previous initramfs cannot automatically recover from a Debian startup failure. Use the SD opt-in marker or restore the v0.1 boot region from PC for recovery. Do not claim automatic post-handoff fallback unless implemented and tested.
7. Fix fallback console: open ttyGS0 **after** creating a new session, not via shell redirection outside `setsid`. For example, test `setsid sh -c 'exec 0<>/dev/ttyGS0; exec 1>&0 2>&0; stty sane; exec sh -i'` in a suitable isolated fallback test; a proper getty/cttyhack approach may be preferable. Confirm job control, Ctrl+C and reconnect behavior. This example is untested on target.
8. Pack a `newc` gzip cpio (root-owned entries, `/init` executable, `/dev/console` and `/dev/null` nodes as v0.1) with existing `rkcrc.py`. Verify the new wrapper and archive contents. No flash until validation passes.

Important correction to the prior v0.2 proposal: it attempted to remove the IP after moving `/dev` and `/sys` while redirecting to `/dev/null`; the old root may no longer have that node. Perform cleanup before moving mounts, or use appropriate paths. Review all post-move operations and console availability. Do not use the prior script blindly.

### C. Install only the new SD boot region when ready

The following is a **proposed, not executed** v0.2 deployment procedure. Keep original v0.1 image safe. Unmount the Debian root and power down before moving SD to PC. On PC, re-identify the SD and ensure all its filesystems are unmounted. Save its MBR and current boot region; do not alter MBR or partition data.

```bash
cd ~/Full_Kitchen/backup
# SD=/dev/sdb  # only after positively identifying the actual card
sudo dd if="$SD" of=sd-mbr-before-v02.bin bs=512 count=1 status=none
sudo dd if="$SD" of=sd-boot-before-v02.img bs=1M skip=60 count=32 status=progress
sha256sum sd-mbr-before-v02.bin sd-boot-before-v02.img
cd extracted
./rkcrc.py verify debian-boot.img
```

Check new payload size <= 32 MiB (33554432 bytes). Construct a new zero-padded 32 MiB partition-region image on PC, not on the live SD, so old ramdisk data is not left behind:

```bash
# Do not execute unless wrapper verification and size check pass.
test "$(stat -c %s debian-boot.img)" -le 33554432 &&
    cp debian-boot.img debian-boot-region.img &&
    truncate -s 32M debian-boot-region.img &&
    ./rkcrc.py verify debian-boot-region.img
```

After user verifies the intended device and backups, write ONLY this region and verify:

```bash
sudo dd if=debian-boot-region.img of="$SD" bs=1M seek=60 conv=notrunc,fsync status=progress
sudo cmp -i 0:62914560 -n 33554432 debian-boot-region.img "$SD"
```

Check that MBR is unchanged against saved sector, and that all other original boot regions remain intact. Return SD to HMI, boot, check USB enumeration and Ethernet, and use the fallback/restoration procedure if Debian fails. Do not flash a fresh full v0.1-style image over the MBR.

### D. Acceptance criteria for v0.2

```bash
# On target after automatic boot, NOT inside a chroot:
cat /etc/os-release
cat /proc/1/comm
readlink /proc/1/exe
findmnt /
cat /proc/cmdline
ip addr
```

Expected: Debian 12, SysVinit as PID 1, `/` mounted from SD ext4, `storagemedia=sd`, correct USB login and/or Ethernet. Test `sleep 30` with Ctrl+C only after a proper controlling tty is established (or use a timeout); verify clean shutdown/reboot, reconnect, persistent writes. Check `/proc/mounts` to ensure the eMMC is not mounted. Prove BusyBox fallback with marker disabled, then re-enable marker. Record actual outputs and update this handoff.

## 12. Later development roadmap

- Establish a secure, reliable SSH connection; configure gateway/DNS or offline host package provisioning as appropriate. Disable temporary root autologin after debugging. No external network services without deliberate configuration.
- Set up a minimal software-rendered GUI. Kernel has no VT support, so ordinary Xorg assumptions may fail. Direct DRM/KMS + evdev is verified; investigate a compatible compositor or SDL/Qt direct KMS backend, or headless X plus a suitable display path. Do not assume Weston/modern Mesa or the existing `myhmi` binary automatically works on the vendor kernel. Test one component at a time.
- Test touchscreen calibration and orientation; select by stable udev/name/USB identity. Determine whether full multitouch is available.
- Assess application dependencies, GPU acceleration, internal ACM interfaces, Wi-Fi/Bluetooth, audio. Record real device tree and firmware dependencies. Keep original blobs private unless redistributable.
- Once Debian boot and GUI are reliable, consider mainline kernel and modern bootloader as separate milestones. A kernel rebuild should address FHANDLE, VT, namespaces, cgroup controllers, ACLs, etc., while preserving board-specific regulators, display/bridge, LPDDR4, Ethernet, USB and storage support.
- Optional internal eMMC deployment only after tested backups, recovery path, reliable SD installation and explicit user approval.

## 13. Prior unsuccessful approaches (do not repeat blindly)

- Generic Armbian Rock Pi 4B Debian Trixie minimal and Ubuntu desktop SD images did not boot into a usable system (black screen, no target Ethernet/ADB, RockUSB Loader appeared). Loader accessed SD with a +4 MiB physical offset. This is not evidence of a bad RK3399 CPU or a broken panel.
- Hybrid SD with factory miniloader, modern Armbian U-Boot FIT repacked as LOADER, separate rkbin trusted firmware, and speculative SD flag failed (no USB/Ethernet). It also omitted the original PARM region. Do not reuse this hybrid as the baseline. Complete factory-based v0.1 succeeded; keep it.
- Fastboot RAM staging blocked by lock; ADB root denied on production Android; no usable Android `su`. Native Linux root is now available independently via SD, so neither obstacle needs bypassing.
- Ordinary zlib CRC32 failed for both KRNL images; custom Rockchip CRC implementation passed all factory tests.
- Original framebuffer writes did not replace the splash until explicit DRM/KMS work. KMS test is proven; avoid chasing display driver rebuilds for that symptom alone.
- Old APT indexes caused 404s; unrestricted foreign armhf indexes also caused errors; AMD64-only config broke Wine dependency resolution. Temporary AMD64+i386 config worked.
- Earlier BusyBox security repository URL returned 404. The exact Bullseye static binary was subsequently obtained and tested; use the local copy instead of redownloading.

## 14. Agent handoff maintenance

Update this document at each verified milestone with the exact last successful command/output, relevant image hashes, filenames, changes made, and next unfinished action. Keep a short separate changelog or build notes if this file grows excessively. Do not store proprietary backups in Git. The user's immediate intent when writing this handoff was to stop for the night and resume later without repeating completed work.
