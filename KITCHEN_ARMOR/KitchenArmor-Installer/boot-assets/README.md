# Required board-specific boot asset (not bundled)

The installer intentionally does not contain the vendor bootloader, kernel, DTB,
trust firmware, or original Android image. These are not generic RK3399 binaries.

On the developer's Linux PC, with the verified working **Debian SD clone**:

```bash
./scripts/export-boot.sh /path/to/KitchenArmor-Debian-v1.0-SketchyScore.img \
    boot-assets/kitchen-boot-prefix.img
```

This copies exactly the first 92 MiB (including the MBR, vendor boot chain and
working v0.3 KRNL initramfs), verifies the expected MBR start and KRNL magic, and
writes a SHA-256 sidecar. The source must be the working SD image, **not** the raw
Android eMMC dump, a standard Armbian image, or a root partition image.

The checks confirm the expected layout, not firmware compatibility or a valid
cryptographic signature. Inspect the prefix for any board-specific provisioning
or confidential information and confirm that you have permission to distribute
the vendor binaries before publishing either file. If redistribution is not
permitted, distribute these scripts only and provide board-specific assets
through the appropriate authorized channel. The extraction excludes the Debian
root filesystem and its accounts, private SSH keys, application state, and logs.

The new image builder creates a new MBR and ext4 filesystem; it keeps boot
payload bytes after sector zero intact. The v0.3 initramfs must recognize
`/dev/mmcblk0p1` at sector 524288, mount ext4, and switch_root to `/sbin/init`
when `/etc/kitchen-rootfs` is present. A stock factory Android boot image cannot
perform this handoff. The original initramfs builder source and exact vendor
asset acquisition procedure are not included because they were not available
for verification when assembling this package. Preserve those separately in
the upstream project if available.
