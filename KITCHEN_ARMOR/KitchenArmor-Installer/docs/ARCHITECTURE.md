# Architecture and technical reference

## Hardware and boot

Reference unit: Kitchen Armor KA22PCAPAIO3, PCB RK3399_DOUBLELINE_V2.1 / DE-PCB00176.
Vendor device tree model: Rockchip RK3399 Evaluation Board v3 (Android) LPDDR4.
Compatible: `rockchip,rk3399-evb-rev3-android-lp4`, `rockchip,rk3399`.
RK3399 (two Cortex-A72, four Cortex-A53), 4 GB LPDDR4, 1920×1080 internal display,
ILITEK USB touch, RT5640 analog codec, device-tree reference to NS4160 amplifier.
Reference kernel: Linux 4.4.126, May 11, 2021, ARM64.

The working SD uses the existing Rockchip vendor boot chain, not a standard
mainline U-Boot/EFI boot path. The custom v0.3 initramfs mounts the SD ext4
partition and uses `switch_root` into the Debian root filesystem.

| Physical SD offset | Content |
|---|---|
| 0–4 MiB | MBR at sector 0; IDB/loader starts at LBA 64 |
| 4–8 MiB | Vendor parameter data |
| 8–12 MiB | Vendor U-Boot |
| 12–16 MiB | Trust firmware |
| 16–20 MiB | Misc vendor area |
| 20–36 MiB | Resource/DTB area |
| 36–60 MiB | Vendor kernel |
| 60–92 MiB | Custom boot/initramfs area (KRNL header at 60 MiB) |
| 92–256 MiB | Reserved/gap, intentionally not copied into new image |
| 256 MiB onward | MBR partition 1, fresh ext4 Debian rootfs |

All offsets are from the successful *SD* boot layout, in binary MiB. Do not
assume loader-mode logical addresses of the original eMMC dump match these
physical offsets. The installer does not recreate the vendor boot chain from
scratch. It requires the extracted 92 MiB working SD prefix. The MBR is rebuilt
with root partition start sector 524288 and checked; sectors 1 onward are
compared byte-for-byte against the prefix after building.

The v0.3 initramfs's expected root device is `/dev/mmcblk0p1`. It uses
`/etc/kitchen-rootfs` as a marker; the older `/etc/kitchen-boot-debian` marker is
also created for compatibility. A `/force-recovery` marker on the SD root
should bypass switch_root in the original v0.3 initramfs; this behavior depends
on the supplied asset. Do not assume it is a secure recovery environment.
Root filesystem UUID is freshly generated and written to `/etc/fstab`.

## Startup sequence

```text
Factory BootROM / IDB / U-Boot / Trust
  -> factory kernel + custom v0.3 initramfs
  -> /dev/mmcblk0p1, switch_root /sbin/init
  -> SysVinit rcS and runlevel 2
       KS: local HTTP server (respawn, admin)
       KG: Weston (once, root, socket wayland-1)
       KB: kitchen-kiosk (once, root orchestration)
            wait for socket -> runtime permissions -> ALSA route
            -> PulseAudio (kiosk) -> select RT5640 sink and volume
            -> wait for HTTP -> Firefox (kiosk)
            -> browser-delayed-startup-finished + 3s -> fullscreen
```

`/etc/inittab` has independent entries because starting the server as a
background child of the kiosk script was unreliable. The factory kernel lacks
VT support; VT gettys are commented out. The original diagnostic USB shell did
not work after switching to Debian; the kit does not enable the broken getty.
`dbus-x11` is used instead of the systemd-oriented user-session package.

The kernel has Android paranoid networking enabled. The fixed Unix groups
`aid_inet` (3003) and `aid_net_raw` (3004) are necessary for the tested users.
The installer also uses `aid_inet` as `_apt`'s primary group because APT drops
supplementary groups; APT on the HMI itself should be retested. Do not replace
SysVinit accidentally with `systemd-sysv` while installing packages.

Weston uses the vendor DRM backend with Pixman; Firefox requests Wayland and
software GL. The original `--kiosk` option caused a protocol error about
1×1 geometry exceeding a 0×0 fullscreen state. The tested workaround uses
normal Firefox startup and privileged AutoConfig to set `win.fullScreen` after
three seconds. No browser content-sandbox disabling flags are used.

## Audio

The card originally appeared as `rockchiprt5640c` (ALSA 0); HDMI was ALSA 1.
The mixer route was disconnected even though ALSA reported successful PCM
playback. The exact successful controls are implemented in `kitchen-audio`:

```text
I²S / IF1 -> DAC MIXL/R INF1 (already on)
 -> Stereo DAC MIXL DAC L1 / MIXR DAC R1
 -> SPK MIXL DAC L1 / MIXR DAC R1
 -> SPOL MIX SPKVOL L / SPOR MIX SPKVOL R
 -> Speaker Channel, Speaker L, Speaker R
```

`kitchen-audio` applies the route once and stores the ALSA state. Later boots
restore it. `kitchen-kiosk` selects either of the observed PulseAudio sink names
(`alsa_output.platform-rt5640-sound.stereo-fallback` or
`alsa_output.0.stereo-fallback`) and sets an explicit 20% software volume by
default. The numerical fallback assumes the same ALSA card enumeration as the
reference unit; validate if hardware is changed. A hardware mixer warning about
missing UCM configuration was observed and did not prevent working audio.
Do not manipulate the amplifier GPIO blindly: the verified routing was enough.

## Security boundary

This is a **local appliance session**, not a locked-down public-access kiosk.
The vendor kernel is old, the compositor and Weston terminal run as root, the
Wayland socket is accessible to the kiosk account, and the vendor/custom boot
chain may expose a privileged recovery shell. A person at the device can exit
Firefox and obtain a root terminal. Do not place it on an untrusted network or
in a public setting that requires isolation until these issues are addressed.
The AutoConfig sandbox is disabled only for the local privileged configuration
file; browser content sandbox settings are not changed. Keep these files
root-owned and do not install arbitrary AutoConfig scripts.

The kit binds the HTTP server to 127.0.0.1. It creates an admin password at build
time (not included here) and disables SSH root login. SSH password auth is
explicitly disabled if a public key is provided. Do not share a built image
with credentials; build one per device. Existing live installations may have
additional legacy accounts or recovery services; audit before deployment.

## Reboot and recovery

Warm restart may leave the reference unit unresponsive. The shutdown logs
showed entry into runlevel 6 and the normal final reboot script was present.
There was no saved pstore panic. This does not establish the root cause.
The SD voltage-switching hypothesis, watchdog and kernel reset path remain
investigations, not implemented fixes. Preserve the known-good original SD.
No kernel/DTB/eMMC changes are made by these scripts. For diagnostics only,
inspect `/sys/kernel/debug/mmc*/ios`, `/sys/fs/pstore/`, and `last -x` if available.
