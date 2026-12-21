# Handoff for Kitchen Armor installer development

This directory is intended to live alongside the existing project in
`FOSSBOSS/HMIs/KITCHEN_ARMOR`, preferably as `installer/`. Do not replace the
upstream historical AGENTS.md; it contains the bootloader recovery work.

## Goal and constraints

Provide a replicable SD-native Debian 12 ARM64 appliance for the 22-inch
Kitchen Armor KA22PCAPAIO3 (RK3399_DOUBLELINE_V2.1). Preserve factory eMMC.
Use the original kernel/DTB and the established custom v0.3 initramfs. Do not
introduce kernel rebuilding, mainline boot experiments, or warm-reboot fixes
into this installer baseline. No hardcoded passwords or host SSH keys.

## Current state

The reference HMI was manually configured and proven to boot native Debian,
run Weston, accept ILITEK touch input, serve local SketchyScore, play audio via
the RT5640, support SSH, and automatically enter fullscreen after Firefox
starts. Automatic browser/server/audio startup was observed on boot before
the final AutoConfig change; delayed fullscreen was separately verified by
manual Firefox launch. Validate the combined cold-boot behavior.
Warm `sudo reboot` remains unresolved. GPU software rendering is intentional.
USB gadget getty is not working; SSH is the administration path.

This installer package was reconstructed from the successful session and
retrieved boot-layout notes. The existing GitHub directory was not accessible
for source comparison. Exact `build-initramfs-v03.sh` and `rkcrc.py` source
were not available; do not claim this kit can recreate their binaries from
stock Android. It exports a reusable boot prefix from a verified SD clone.
A full hardware run and fresh debootstrap build are outstanding.

## Files and ownership

- `install.sh`: Debian-side configuration, usable on the matching live target
  or from the image builder's ARM64 chroot.
- `scripts/export-boot.sh`: 92 MiB prefix extraction from known-good SD clone.
- `scripts/build-image.sh`: fresh image generation with MBR partition 1 at
  256 MiB, ext4 legacy-compatible features, ARM64 debootstrap and configuration.
- `scripts/flash-image.sh`: explicit destructive write to verified spare SD,
  safety checks and readback. Never run on eMMC or system disk.
- `config/`: installed shell scripts, package list, audio route, Bash setup,
  Firefox AutoConfig and boot volume defaults.
- `docs/`: architecture, security limitations, validation checklist.
- `tests/check.sh`: non-destructive host smoke checks, including synthetic boot
  header and partition metadata. This does not emulate the board.

## Next work

1. Export the prefix from the user's freshly cloned known-good SD; review
   binary redistribution permission and any provisioning data. Keep firmware
   out of git unless publication is explicitly authorized.
2. Build a fresh image on a real Linux host using the documented dependencies
   and a pinned SketchyScore commit. Record the installed package versions
   and hashes, and retain the build log.
3. Cold-boot the spare SD and run `docs/VALIDATION.md`. Fix only divergences
   observed on that test. Keep the original card untouched.
4. If desired, add the original initramfs builder and verified factory-asset
   extraction instructions to upstream. Record the exact physical offsets and
   CRC format; do not confuse loader-relative eMMC offsets with SD offsets.
5. Investigate warm restart on a separate experimental branch/card.

Do not assume the reference IP, machine hostname, user IDs, or filesystem UUID
will be reproduced on a new device. Runtime names and group permissions matter.
The graphical terminal is root by design in this baseline; a public-facing
locked-down kiosk is a different task and requires additional hardening.
