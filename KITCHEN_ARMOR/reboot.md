
https://github.com/FOSSBOSS/HMIs/blob/main/KITCHEN_ARMOR/my_hardware.md
this is my hardware
Rockchip RK3399_DOUBLELINE_V2.1

The lshw output from your my_hardware.md file pinpoints the exact issue:
1. Product string: Rockchip RK3399 Evaluation Board v3 (Android) LPDDR4 — you are running a Rockchip BSP / Android-derived kernel and DTB (st_gmac driverversion=March_2013 confirms a vendor 4.4 or 4.19 BSP kernel) on a commercial industrial motherboard (RK3399_DOUBLELINE_V2.1).
2. Root filesystem: Mounted on /dev/mmcblk0p1 (your 64GB SanDisk SD card), while an onboard eMMC (BJTD4R, 32GB) sits on /dev/mmcblk1.
Because this is an Android-derived RK3399 BSP running off an SD card, you are almost certainly hitting one of two classic RK3399 issues:

Culprit A: The Android Bootloader on eMMC vs. Your Linux SD Card

On RK3399 boards originally shipped with Android, the vendor U-Boot (idbloader.img + uboot.img + trust.img) resides on the onboard eMMC (/dev/mmcblk1).
• On a cold power-on, the RK3399 BootROM checks SPI → eMMC → SD, or vendor U-Boot checks for a bootable SD card (extlinux.conf / boot.scr) and boots /dev/mmcblk0p1.
• On a warm reboot, the RK3399 BROM_BOOTSOURCE register or the RK808 PMIC rails (vccio_sd) stay latched at 1.8V (UHS-I mode) instead of resetting to 3.3V. When the SoC restarts, neither the BootROM nor U-Boot can initialize the SanDisk SD card at 1.8V, so it either drops into Maskrom/Loader mode or tries to boot a half-wiped/missing Android partition on /dev/mmcblk1 and hangs.

Culprit B: The rk3399-evb-v3-android Reboot Notifier / PMIC Hook

The rk3399-evb-v3-android Device Tree configures rockchip,reboot-mode (writing magic values like BOOT_NORMAL into PMU SYS_REG2 for Android's bootloader) and uses the RK808 PMIC (rk808-rtc / rk808-regulator). On custom carrier boards like RK3399_DOUBLELINE_V2.1, the PMIC reset line (PMIC_SLEEP / RESETB) often does not power-cycle the SD card's VCC3V0_SD regulator during a warm reset unless explicitly forced.

Concrete Fixes for Your Exact Setup


Fix 1: Disable 1.8V UHS-I Switching on the SD Card (&sdmmc)

This is the highest-probability fix for an RK3399 booting Linux from /dev/mmcblk0. Keeping the SD interface at 3.3V ensures the BootROM and U-Boot can always read /dev/mmcblk0 after a warm reboot.
1. Locate your active .dtb file (usually in /boot/ or /boot/dtb/rockchip/):bash
cat /proc/device-tree/model
find /boot -name "*.dtb"
Use code with caution.
2. Back it up and decompile it:bash
sudo cp /boot/rk3399-evb-v3-android.dtb /boot/rk3399-evb-v3-android.dtb.bak
dtc -I dtb -O dts -o /tmp/board.dts /boot/rk3399-evb-v3-android.dtb
Use code with caution.
(Replace the filename with the actual .dtb referenced in your /boot/extlinux/extlinux.conf or boot.cmd.)
3. Edit /tmp/board.dts: Search for the dwmmc@fe320000 (which maps to mmc0 / SD card) block.
	• Remove any lines containing sd-uhs-sdr104;, sd-uhs-sdr50;, sd-uhs-sdr25;, sd-uhs-sdr12;, or sd-uhs-ddr50;.
	• Add no-1-8-v; inside that dwmmc@fe320000 node.
4. Recompile and test:bash
sudo dtc -I dts -O dtb -o /boot/rk3399-evb-v3-android.dtb /tmp/board.dts
sync
Use code with caution.
Power-cycle the board once so it boots cleanly at 3.3V, then test sudo reboot.

Fix 2: Force Hardware Watchdog Reset on Reboot (dw_wdt)

If the board hangs inside the kernel's psci_sys_reset or rk808_device_shutdown handler before the SoC even reaches the BootROM, the RK3399's DesignWare watchdog (ff848000.watchdog) will force a hard hardware reset.
1. Test if the watchdog works right now:bash
ls -l /dev/watchdog*
sync && sudo sh -c 'echo 1 > /dev/watchdog'
Use code with caution.
(Wait 15–30 seconds. If the board reboots cleanly, the watchdog hardware reset bypasses the hang.)
2. Make systemd trigger it automatically on every reboot:
Edit /etc/systemd/system.conf and uncomment/set:ini
RuntimeWatchdogSec=15s
RebootWatchdogSec=20s
Use code with caution.
Reload systemd (sudo systemctl daemon-reexec) and test sudo reboot. Even if the kernel freezes at Restarting system, the hardware watchdog will reset the SoC 20 seconds later.

Fix 3: Check What Is on /dev/mmcblk1 (eMMC) & Move Bootloader/OS There

Your lshw shows a 32GB eMMC (mmc1 / /dev/mmcblk1). If you don't need the old Android installation on /dev/mmcblk1, booting directly from eMMC is both faster and immune to the SD card 1.8V BootROM bug:
• Check existing partitions with sudo fdisk -l /dev/mmcblk1.
• Note: Do not overwrite the first 16MB of /dev/mmcblk1 (sectors 64 to 32768) unless you have a matching U-Boot/trust image for RK3399_DOUBLELINE_V2.1, because that is where your board's proprietary LPDDR4 training blob (idbloader) lives. You can safely clone your root partition (/dev/mmcblk0p1) onto an eMMC data partition and point root=/dev/mmcblk1pX in extlinux.conf while keeping the vendor bootloader intact.

Quick Diagnostic Check (If You Have Serial Access)

I noticed you have an Exar XR21V1414 4-channel USB UART attached on Bus 004 (lsusb). If you hook one of its channels to the RK3399's debug UART2 header (typically 1500000 baud, 8N1) and run sudo reboot, the last 5 lines printed will immediately tell you whether it stops in the kernel (reboot: Restarting system), TF-A (BL31), or U-Boot (MMC: dwmmc@fe320000: 1).
