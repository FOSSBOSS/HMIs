## KA-22PCAPAIO3 internals
## install some tools:: 
```adb
sudo apt install device-tree-compiler rkdeveloptool
sudo apt install adb fastboot
```
## UART
Lower right corner on main board. 
```uart
UART=2
Baudrate=1500000
Data bits=8
Parity=None
Stop bits=1
``` 



## ADB
```adb
$ adb shell getprop | grep -Ei 'board|hardware|platform|manufacturer|fingerprint|product'
* daemon not running; starting now at tcp:5037
* daemon started successfully
adb: device unauthorized.
This adb server's $ADB_VENDOR_KEYS is not set
Try 'adb kill-server' if that seems wrong.
Otherwise check for a confirmation dialog on your device.
sn@ker:~$ adb shell getprop | grep -Ei 'board|hardware|platform|manufacturer|fingerprint|product'
[ro.board.platform]: [rk3399]
[ro.boot.hardware]: [rk30board]
[ro.bootimage.build.fingerprint]: [Android/rk3399_all/rk3399_all:7.1.2/NHG47K/user.rd123456.20210511.185511:user/release-keys]
[ro.build.fingerprint]: [Android/rk3399_all/rk3399_all:7.1.2/NHG47K/user.rd123456.20210511.185511:user/release-keys]
[ro.build.product]: [rk3399_all]
[ro.hardware]: [rk30board]
[ro.product.board]: [rk30sdk]
[ro.product.brand]: [Android]
[ro.product.cpu.abi]: [arm64-v8a]
[ro.product.cpu.abilist]: [arm64-v8a,armeabi-v7a,armeabi]
[ro.product.cpu.abilist32]: [armeabi-v7a,armeabi]
[ro.product.cpu.abilist64]: [arm64-v8a]
[ro.product.device]: [rk3399_all]
[ro.product.first_api_level]: [25]
[ro.product.locale]: [en-US]
[ro.product.manufacturer]: [rockchip]
[ro.product.model]: [KA-22PCAPAIO3]
[ro.product.name]: [rk3399_all]
[ro.product.usbfactory]: [rockchip_usb]
[ro.product.version]: [1.0.5]
[ro.target.product]: [tablet]
[sys_graphic.cam_camboard.ver]: [0x0.0xf.0x0]

```
## Chip ID
```Chip_ID
$ sudo rkdeveloptool read-chip-info
sudo rkdeveloptool read-flash-info

Chip Info:  43 30 33 33 0 0 0 0 0 0 0 0 30 30 31 56
Flash Info:
	Manufacturer: SAMSUNG, value=00
	Flash Size: 29820 MB
	Flash Size: 61071360 Sectors
	Block Size: 512 KB
	Page Size: 2 KB
	ECC Bits: 0
	Access Time: 40
	Flash CS: Flash<0> 

```

## DEVICE ID
```ID_DEV
adb shell cat /proc/device-tree/compatible | tr '\0' '\n'
adb shell uname -a
adb shell cat /proc/version
adb shell cat /proc/cmdline
Rockchip RK3399 Evaluation Board v3 (Android) LPDDR4
rockchip,android
rockchip,rk3399-evb-rev3-android-lp4
rockchip,rk3399
Linux localhost 4.4.126 #2 SMP PREEMPT Tue May 11 18:33:27 CST 2021 aarch64
Linux version 4.4.126 (rd123456@ubuntu) (gcc version 6.3.1 20170404 (Linaro GCC 6.3-2017.05) ) #2 SMP PREEMPT Tue May 11 18:33:27 CST 2021
/system/bin/sh: cat: /proc/cmdline: Permission denied

```
## root?
```root 
~$ adb shell id
adb shell 'su -c id'
uid=2000(shell) gid=2000(shell) groups=2000(shell),1004(input),1007(log),1011(adb),1015(sdcard_rw),1028(sdcard_r),3001(net_bt_admin),3002(net_bt),3003(inet),3006(net_bw_stats),3009(readproc) context=u:r:shell:s0
/system/bin/sh: su: not found

```

## STORAGE
```storage
$ adb shell cat /proc/partitions
adb shell ls -l /dev/block/by-name/
adb shell ls -l /dev/block/platform/
adb shell cat /proc/meminfo
major minor  #blocks  name

   1        0       8192 ram0
   1        1       8192 ram1
   1        2       8192 ram2
   1        3       8192 ram3
   1        4       8192 ram4
   1        5       8192 ram5
   1        6       8192 ram6
   1        7       8192 ram7
   1        8       8192 ram8
   1        9       8192 ram9
   1       10       8192 ram10
   1       11       8192 ram11
   1       12       8192 ram12
   1       13       8192 ram13
   1       14       8192 ram14
   1       15       8192 ram15
 254        0     520912 zram0
 179        0   30535680 mmcblk1
 179        1       4096 mmcblk1p1
 179        2       4096 mmcblk1p2
 179        3       4096 mmcblk1p3
 179        4      16384 mmcblk1p4
 179        5      24576 mmcblk1p5
 179        6      32768 mmcblk1p6
 179        7      65536 mmcblk1p7
 179        8     114688 mmcblk1p8
 179        9     131072 mmcblk1p9
 179       10    1572864 mmcblk1p10
 179       11      16384 mmcblk1p11
 179       12         32 mmcblk1p12
 179       13       4096 mmcblk1p13
 179       14        512 mmcblk1p14
 179       15   28536288 mmcblk1p15
 179       96       4096 mmcblk1rpmb
 179       64       4096 mmcblk1boot1
 179       32       4096 mmcblk1boot0
 252        0    1548288 dm-0
 252        1   28536288 dm-1
ls: /dev/block/by-name/: No such file or directory
total 0
drwxr-xr-x 4 root root 460 2013-01-18 08:50 fe330000.sdhci
MemTotal:        3936668 kB
MemFree:         1906704 kB
MemAvailable:    3094304 kB
Buffers:           44900 kB
Cached:          1196596 kB
SwapCached:            0 kB
Active:           902288 kB
Inactive:         844468 kB
Active(anon):     509720 kB
Inactive(anon):    84432 kB
Active(file):     392568 kB
Inactive(file):   760036 kB
Unevictable:         256 kB
Mlocked:             256 kB
SwapTotal:        520908 kB
SwapFree:         520908 kB
Dirty:                44 kB
Writeback:             0 kB
AnonPages:        505532 kB
Mapped:           754696 kB
Shmem:             88908 kB
Slab:             177008 kB
SReclaimable:     136948 kB
SUnreclaim:        40060 kB
KernelStack:       16448 kB
PageTables:        20476 kB
NFS_Unstable:          0 kB
Bounce:                0 kB
WritebackTmp:          0 kB
CommitLimit:     2489240 kB
Committed_AS:   40158120 kB
VmallocTotal:   258867136 kB
VmallocUsed:           0 kB
VmallocChunk:          0 kB
CmaTotal:          16384 kB
CmaFree:           14924 kB

```

## Device Tree
source: <a href="https://github.com/54shady/qop_kernel/blob/master/arch/arm64/boot/dts/rockchip/rk3399-evb-rev3-android-lp4.dts"> Kitche Armor device tree</a>
- verified from device
```tree
 adb pull /proc/device-tree ./kitchen-armor-dt
dtc -I fs -O dts -o kitchen-armor.dts kitchen-armor-dt
/proc/device-tree/: 3134 files pulled, 0 skipped. 0.0 MB/s (35314 bytes in 27.741s)
kitchen-armor.dts: Warning (unit_address_vs_reg): /ramoops_mem: node has a reg or ranges property, but no unit name
kitchen-armor.dts: Warning (unit_address_vs_reg): /usb@fe800000: node has a unit name, but no reg or ranges property
kitchen-armor.dts: Warning (unit_address_vs_reg): /usb@fe900000: node has a unit name, but no reg or ranges property
kitchen-armor.dts: Warning (unit_address_vs_reg): /memory: node has a reg or ranges property, but no unit name
kitchen-armor.dts: Warning (unit_address_format): /reserved-memory/drm-logo@00000000: unit name should not have leading 0s
kitchen-armor.dts: Warning (unit_address_format): /reserved-memory/stb-devinfo@00000000: unit name should not have leading 0s
kitchen-armor.dts: Warning (unit_address_format): /i2c@ff3d0000/tc358775@0f: unit name should not have leading 0s
kitchen-armor.dts: Warning (i2c_bus_reg): /i2c@ff3d0000/tc358775@0f: I2C bus unit address format error, expected "f"
kitchen-armor.dts: Warning (avoid_unnecessary_addr_size): /dp@fec00000: unnecessary #address-cells/#size-cells without "ranges", "dma-ranges" or child "reg" property
kitchen-armor.dts: Warning (avoid_unnecessary_addr_size): /dp@fec00000/ports: unnecessary #address-cells/#size-cells without "ranges", "dma-ranges" or child "reg" property
kitchen-armor.dts: Warning (avoid_unnecessary_addr_size): /dsi@ff968000: unnecessary #address-cells/#size-cells without "ranges", "dma-ranges" or child "reg" property
kitchen-armor.dts: Warning (avoid_unnecessary_addr_size): /hdmi@ff940000: unnecessary #address-cells/#size-cells without "ranges", "dma-ranges" or child "reg" property
kitchen-armor.dts: Warning (avoid_unnecessary_addr_size): /syscon@ff320000: unnecessary #address-cells/#size-cells without "ranges", "dma-ranges" or child "reg" property
kitchen-armor.dts: Warning (unique_unit_address): /rkisp1@ff910000: duplicate unit-address (also used in node /isp@ff910000)
kitchen-armor.dts: Warning (unique_unit_address): /rkisp1@ff920000: duplicate unit-address (also used in node /isp@ff920000)
kitchen-armor.dts: Warning (unique_unit_address): /reserved-memory/drm-logo@00000000: duplicate unit-address (also used in node /reserved-memory/stb-devinfo@00000000)
kitchen-armor.dts: Warning (clocks_property): /dp@fec00000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dp@fec00000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dp@fec00000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dp@fec00000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /watchdog@ff848000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff8f0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff8f0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff8f0000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff8f0000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /sdhci@fe330000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /sdhci@fe330000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iep@ff670000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iep@ff670000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff924000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff924000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /cpus/cpu@101:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /cpus/cpu@100:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /cpus/cpu@3:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /cpus/cpu@1:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /cpus/cpu@2:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /cpus/cpu@0:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dsi@ff968000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dsi@ff968000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dsi@ff968000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1d0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1d0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff120000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff120000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff140000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff140000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff1b0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff1b0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2s@ff8a0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2s@ff8a0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff200000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff200000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vpu_service@ff650000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vpu_service@ff650000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3c0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3c0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3c0000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /display-subsystem:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /display-subsystem:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dfi@ff630000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pcie-phy:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkvdec@ff660000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkvdec@ff660000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkvdec@ff660000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkvdec@ff660000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /amba/dma-controller@ff6d0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /amba/dma-controller@ff6e0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff920000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff920000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff920000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff920000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff920000:clocks: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff910000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff910000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff910000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff910000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rkisp1@ff910000:clocks: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spdif@ff870000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spdif@ff870000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe340000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe340000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe340000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /voppwm@ff8f01a0:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2s@ff880000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2s@ff880000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff914000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff914000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff150000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff150000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff900000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff900000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff900000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /vop@ff900000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /phy@ff800000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /phy@ff800000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pcie@f8000000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pcie@f8000000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pcie@f8000000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pcie@f8000000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 10 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /ethernet@fe300000:clocks: cell 12 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1e0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1e0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff130000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff130000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff1a0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff1a0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pinctrl/gpio4@ff790000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pinctrl/gpio3@ff788000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pinctrl/gpio1@ff730000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pinctrl/gpio0@ff720000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pinctrl/gpio2@ff780000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pwm@ff420020:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rktimer@ff850000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rktimer@ff850000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 10 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 12 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 14 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 16 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff910000:clocks: cell 18 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff903f00:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff903f00:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /saradc@ff100000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /saradc@ff100000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3e0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3e0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3e0000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pwm@ff420000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe310000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe310000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe310000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe310000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe800000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe800000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe800000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe800000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe900000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe900000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe900000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe900000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff370000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff370000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /edp@ff970000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /edp@ff970000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi@ff940000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi@ff940000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi@ff940000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi@ff940000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi@ff940000:clocks: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1f0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1f0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /tsadc@ff260000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /tsadc@ff260000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff3c0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff3c0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff650800:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff650800:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /opp-table0:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /opp-table1:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /phy@ff7c0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /phy@ff7c0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /gpu@ff9a0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff180000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff180000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /voppwm@ff9001a0:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff8f3f00:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff8f3f00:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1c0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff1c0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe320000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe320000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe320000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dwmmc@fe320000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff660480:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /iommu@ff660480:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /efuse@ff690000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dmc:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /sdio-pwrseq:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff190000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /serial@ff190000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pwm@ff420010:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff3e0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff3e0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff320000/pmu-pvtm:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff350000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /spi@ff350000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rga@ff680000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rga@ff680000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /rga@ff680000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3a0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3a0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe3a0000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/pvtm:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/pvtm:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/pvtm:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/pvtm:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/phy@f780:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/usb2-phy@e460:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/mipi-dphy-rx0:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/mipi-dphy-rx0:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/mipi-dphy-rx0:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /syscon@ff770000/usb2-phy@e450:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff3d0000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff3d0000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2s@ff890000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2s@ff890000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dsi@ff960000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dsi@ff960000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /dsi@ff960000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 10 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 12 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 14 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 16 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 18 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 20 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 22 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /isp@ff920000:clocks: cell 24 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi-hdcp2@ff988000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi-hdcp2@ff988000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /hdmi-hdcp2@ff988000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe380000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe380000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /usb@fe380000:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /pwm@ff420030:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vcodec@31:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vcodec@31:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_iep@34:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_iep@34:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_perihp@14:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_perihp@14/pd_sd@27:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_perihp@14/pd_sd@27:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_gpu@35:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_edp@25:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_gmac@22:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_gmac@22:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_emmc@23:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_rga@33:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_rga@33:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_sdioaudio@28:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_usb3@24:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_isp1@20:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_isp1@20:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_hdcp@21:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_hdcp@21:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_hdcp@21:clocks: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_tcpc0@RK3399_PD_TCPC0:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_tcpc0@RK3399_PD_TCPC0:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_isp0@19:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_isp0@19:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_vo@16/pd_vopl@18:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_vo@16/pd_vopl@18:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_vo@16/pd_vopb@17:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_vo@16/pd_vopb@17:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_tcpc1@RK3399_PD_TCPC1:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vio@15/pd_tcpc1@RK3399_PD_TCPC1:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vdu@32:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /power-management@ff310000/power-controller/pd_vdu@32:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff160000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff160000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff110000:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff110000:clocks: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /i2c@ff110000/rt5640@1c:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (clocks_property): /wireless-bluetooth:clocks: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (cooling_device_property): /thermal-zones/soc-thermal/cooling-maps/map1:cooling-device: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (cooling_device_property): /thermal-zones/soc-thermal/cooling-maps/map2:cooling-device: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (cooling_device_property): /thermal-zones/soc-thermal/cooling-maps/map0:cooling-device: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1d0000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1d0000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /i2s@ff8a0000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /i2s@ff8a0000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff200000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff200000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spdif@ff870000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /i2s@ff880000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /i2s@ff880000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1e0000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1e0000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1f0000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1f0000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1c0000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /spi@ff1c0000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /i2s@ff890000:dmas: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (dmas_property): /i2s@ff890000:dmas: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (io_channels_property): /rockchip-key:io-channels: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /vop@ff8f0000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /iep@ff670000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /vpu_service@ff650000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /rkvdec@ff660000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /rkisp1@ff920000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /rkisp1@ff910000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /vop@ff900000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /isp@ff910000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (iommus_property): /isp@ff920000:iommus: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /dp@fec00000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /dp@fec00000:phys: cell 1 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /sdhci@fe330000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /usb@fe3c0000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /pcie@f8000000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /usb@fe3e0000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /usb@fe800000/dwc3@fe800000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /usb@fe900000/dwc3@fe900000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /usb@fe3a0000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (phys_property): /usb@fe380000:phys: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /dp@fec00000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /vop@ff8f0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /sdhci@fe330000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iep@ff670000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iommu@ff924000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /dsi@ff968000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /i2s@ff8a0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /spi@ff200000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /vpu_service@ff650000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /usb@fe3c0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /rkvdec@ff660000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /rkisp1@ff920000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /rkisp1@ff910000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /spdif@ff870000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /i2s@ff880000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iommu@ff914000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /vop@ff900000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /phy@ff800000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /ethernet@fe300000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /isp@ff910000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iommu@ff903f00:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /usb@fe3e0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /dwmmc@fe310000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /usb@fe800000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /usb@fe900000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /edp@ff970000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /hdmi@ff940000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iommu@ff650800:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /phy@ff7c0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /gpu@ff9a0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iommu@ff8f3f00:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /dwmmc@fe320000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /iommu@ff660480:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /rga@ff680000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /usb@fe3a0000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /syscon@ff770000/mipi-dphy-rx0:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /i2s@ff890000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /dsi@ff960000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /isp@ff920000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (power_domains_property): /usb@fe380000:power-domains: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (pwms_property): /backlight:pwms: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (pwms_property): /vdd-center:pwms: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /dp@fec00000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /dp@fec00000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /dp@fec00000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /dp@fec00000:resets: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vop@ff8f0000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vop@ff8f0000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vop@ff8f0000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /dsi@ff968000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vpu_service@ff650000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vpu_service@ff650000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie-phy:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rkvdec@ff660000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rkvdec@ff660000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rkvdec@ff660000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rkvdec@ff660000:resets: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rkvdec@ff660000:resets: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rkvdec@ff660000:resets: cell 10 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vop@ff900000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vop@ff900000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /vop@ff900000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /phy@ff800000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /phy@ff800000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /phy@ff800000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 8 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 10 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /pcie@f8000000:resets: cell 12 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /ethernet@fe300000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /isp@ff910000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /isp@ff910000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /saradc@ff100000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /usb@fe800000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /usb@fe900000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /edp@ff970000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /tsadc@ff260000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /phy@ff7c0000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /phy@ff7c0000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /phy@ff7c0000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /syscon@ff320000/pmu-pvtm:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rga@ff680000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rga@ff680000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /rga@ff680000:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /syscon@ff770000/pvtm:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /syscon@ff770000/pvtm:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /syscon@ff770000/pvtm:resets: cell 4 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /syscon@ff770000/pvtm:resets: cell 6 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /dsi@ff960000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /isp@ff920000:resets: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (resets_property): /isp@ff920000:resets: cell 2 is not a phandle reference
kitchen-armor.dts: Warning (sound_dai_property): /rt5640-sound/simple-audio-card,cpu:sound-dai: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (sound_dai_property): /rt5640-sound/simple-audio-card,codec:sound-dai: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (sound_dai_property): /spdif-sound/simple-audio-card,cpu:sound-dai: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (sound_dai_property): /spdif-sound/simple-audio-card,codec:sound-dai: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (sound_dai_property): /hdmi-sound/simple-audio-card,cpu:sound-dai: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (sound_dai_property): /hdmi-sound/simple-audio-card,codec:sound-dai: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (thermal_sensors_property): /thermal-zones/gpu-thermal:thermal-sensors: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (thermal_sensors_property): /thermal-zones/soc-thermal:thermal-sensors: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /run_control/led_red:gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /run_control/led_green:gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /rockchip-key/power-key:gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /vcc-lcd:gpio: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /pcie@f8000000:ep-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /ethernet@fe300000:wolirq-gpio: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /backlight:enable-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /vcc5v0-host-regulator:gpio: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /i2c@ff3c0000/syr828@41:vsel-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /i2c@ff3c0000/syr827@40:vsel-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /sdio-pwrseq:reset-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /otg-vbus-regulator:gpio: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /dsi@ff960000/panel@0:reset-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /dsi@ff960000/panel@0:enable-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (gpios_property): /i2c@ff110000/rt5640@1c:ns4160-gpios: cell 0 is not a phandle reference
kitchen-armor.dts: Warning (graph_child_address): /dp@fec00000/ports: graph node has single child node 'port', #address-cells/#size-cells are not necessary
kitchen-armor.dts: Warning (graph_child_address): /edp@ff970000/ports: graph node has single child node 'port@0', #address-cells/#size-cells are not necessary

```
## inputs
```inputs
~$ adb shell cat /proc/bus/input/devices
I: Bus=0000 Vendor=0001 Product=0001 Version=0100
N: Name="rk_headset"
P: Phys=
S: Sysfs=/devices/platform/rk_headset/input/input0
U: Uniq=
H: Handlers=event0 
B: PROP=0
B: EV=3
B: KEY=400000000 0 0 0

I: Bus=0019 Vendor=0001 Product=0001 Version=0100
N: Name="rk29-keypad"
P: Phys=gpio-keys/input0
S: Sysfs=/devices/platform/rockchip-key/input/input1
U: Uniq=
H: Handlers=event1 keychord 
B: PROP=0
B: EV=3
B: KEY=100000 40008000 1c004000000000 800000000000000

I: Bus=0003 Vendor=222a Product=0001 Version=0110
N: Name="ILITEK ILITEK-TP"
P: Phys=usb-fe380000.usb-1.2/input0
S: Sysfs=/devices/platform/fe380000.usb/usb1/1-1/1-1.2/1-1.2:1.0/0003:222A:0001.0001/input/input2
U: Uniq=
H: Handlers=event2 cpufreq dmcfreq 
B: PROP=2
B: EV=b
B: KEY=400 0 0 0 0 0
B: ABS=260800000000003

```

## pictures
<img src="imgs/IMG_20261218_173030556_HDR.jpg">

<img src="imgs/IMG_20261218_173115397_HDR.jpg">

<img src="imgs/IMG_20261218_173721409_HDR.jpg">

<img src="imgs/IMG_20261218_173733961_HDR.jpg">

<img src="imgs/IMG_20261218_173903098_HDR.jpg">

<img src="imgs/IMG_20261218_174043701_HDR.jpg">

<img src="imgs/IMG_20261218_174050471_HDR.jpg">

<img src="imgs/IMG_20261218_174054413_HDR.jpg">

<img src="imgs/IMG_20261218_174103120_HDR.jpg">

<img src="imgs/IMG_20261218_174112392_HDR.jpg">

<img src="imgs/IMG_20261218_174114398_HDR.jpg">

<img src="imgs/IMG_20261218_174130331_HDR.jpg">

<img src="imgs/IMG_20261218_174145921_HDR.jpg">

<img src="imgs/IMG_20261218_174148350_HDR.jpg">

<img src="imgs/IMG_20261218_174158987_HDR.jpg">

<img src="imgs/IMG_20261218_174202972_HDR.jpg">

<img src="imgs/IMG_20261218_174206981_HDR.jpg">

<img src="imgs/IMG_20261218_174208803_HDR.jpg">

<img src="imgs/IMG_20261218_174211275_HDR.jpg">

<img src="imgs/IMG_20261218_174213679_HDR.jpg">

<img src="imgs/IMG_20261218_174223787_HDR.jpg">

<img src="imgs/IMG_20261218_174230489_HDR.jpg">

<img src="imgs/IMG_20261218_174234857_HDR.jpg">

<img src="imgs/IMG_20261218_174237925_HDR.jpg">

<img src="imgs/IMG_20261218_174244787_HDR.jpg">

<img src="imgs/IMG_20261218_174305540_HDR.jpg">

<img src="imgs/IMG_20261218_174308845_HDR.jpg">

## boot img
```boot_img
sn@ker:~/kitchen-armor-backup$ sudo chown sn:sn boot-region.img 
sn@ker:~/kitchen-armor-backup$ ls -lh boot-region.img
file boot-region.img
xxd -l 512 boot-region.img
strings -a boot-region.img | grep -Ei 'uboot|u-boot|mtdparts|rk3399|parameter|firmware'
-rw-r--r-- 1 sn sn 16M Dec 18 19:03 boot-region.img
boot-region.img: Par archive data
00000000: 5041 524d 8d03 0000 4649 524d 5741 5245  PARM....FIRMWARE
00000010: 5f56 4552 3a20 372e 310d 0a4d 4143 4849  _VER: 7.1..MACHI
00000020: 4e45 5f4d 4f44 454c 3a20 524b 3333 3939  NE_MODEL: RK3399
00000030: 0d0a 4d41 4348 494e 455f 4944 3a20 3030  ..MACHINE_ID: 00
00000040: 370d 0a4d 414e 5546 4143 5455 5245 523a  7..MANUFACTURER:
00000050: 2052 4b33 3339 390d 0a4d 4147 4943 3a20   RK3399..MAGIC: 
00000060: 3078 3530 3431 3532 3442 0d0a 4154 4147  0x5041524B..ATAG
00000070: 3a20 3078 3030 3230 3038 3030 0d0a 4d41  : 0x00200800..MA
00000080: 4348 494e 453a 2033 3339 390d 0a43 4845  CHINE: 3399..CHE
00000090: 434b 5f4d 4153 4b3a 2030 7838 300d 0a50  CK_MASK: 0x80..P
000000a0: 5752 5f48 4c44 3a20 302c 302c 412c 302c  WR_HLD: 0,0,A,0,
000000b0: 310d 0a23 4b45 524e 454c 5f49 4d47 3a20  1..#KERNEL_IMG: 
000000c0: 3078 3030 3238 3030 3030 0d0a 2346 4454  0x00280000..#FDT
000000d0: 5f4e 414d 453a 2072 6b2d 6b65 726e 656c  _NAME: rk-kernel
000000e0: 2e64 7462 0d0a 2352 4543 4f56 4552 5f4b  .dtb..#RECOVER_K
000000f0: 4559 3a20 312c 312c 302c 3230 2c30 0d0a  EY: 1,1,0,20,0..
00000100: 2369 6e20 7365 6374 696f 6e3b 2070 6572  #in section; per
00000110: 2073 6563 7469 6f6e 2035 3132 2830 7832   section 512(0x2
00000120: 3030 2920 6279 7465 730d 0a43 4d44 4c49  00) bytes..CMDLI
00000130: 4e45 3a20 636f 6e73 6f6c 653d 7474 7946  NE: console=ttyF
00000140: 4951 3020 616e 6472 6f69 6462 6f6f 742e  IQ0 androidboot.
00000150: 6261 7365 6261 6e64 3d4e 2f41 2061 6e64  baseband=N/A and
00000160: 726f 6964 626f 6f74 2e73 656c 696e 7578  roidboot.selinux
00000170: 3d70 6572 6d69 7373 6976 6520 616e 6472  =permissive andr
00000180: 6f69 6462 6f6f 742e 6861 7264 7761 7265  oidboot.hardware
00000190: 3d72 6b33 3062 6f61 7264 2061 6e64 726f  =rk30board andro
000001a0: 6964 626f 6f74 2e63 6f6e 736f 6c65 3d74  idboot.console=t
000001b0: 7479 4649 5130 2069 6e69 743d 2f69 6e69  tyFIQ0 init=/ini
000001c0: 7420 6d74 6470 6172 7473 3d72 6b32 3978  t mtdparts=rk29x
000001d0: 786e 616e 643a 3078 3030 3030 3230 3030  xnand:0x00002000
000001e0: 4030 7830 3030 3032 3030 3028 7562 6f6f  @0x00002000(uboo
000001f0: 7429 2c30 7830 3030 3032 3030 3040 3078  t),0x00002000@0x
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
FIRMWARE_VER: 7.1
MACHINE_MODEL: RK3399
MANUFACTURER: RK3399
CMDLINE: console=ttyFIQ0 androidboot.baseband=N/A androidboot.selinux=permissive androidboot.hardware=rk30board androidboot.console=ttyFIQ0 init=/init mtdparts=rk29xxnand:0x00002000@0x00002000(uboot),0x00002000@0x00004000(trust),0x00002000@0x00006000(misc),0x00008000@0x00008000(resource),0x0000C000@0x00010000(kernel),0x00010000@0x0001C000(boot),0x00020000@0x0002C000(recovery),0x00038000@0x0004C000(backup),0x00040000@0x00084000(cache),0x00300000@0x000C4000(system),0x00008000@0x003C4000(metadata),0x00000040@0x003CC000(verity_mode),0x00002000@0x003CC040(reserved),0x00000400@0x003CE040(frp),-@0x003CE440(userdata)
rk3399_io_domain_init
dwc3_uboot_init
rockchip,rk3399-mipi-dsi
rockchip,rk3399-edp
rockchip,rk3399-dw-hdmi
rockchip,rk3399-vop-big
rockchip,rk3399-vop-lit
U-Boot 2014.10-RK3399-06 (May 11 2021 - 18:54:58)
CPU: rk3399
W: Invalid Parameter's tag (0x%08X)!
E: Invalid parameter length(%d)!
Invalid parameter
read parameter fail
mtdparts=
FIRMWARE_VER:
parameter error.
mtdparts
0x00002000@0x00000000(parameter),%s
Write parameter
rockchip,uboot-charge
can't find dts node for uboot-charge
rockchip,uboot-exit-charge-level
capacity == %d, exit_uboot_cap == %d
bat_voltage == %d, exit_uboot_voltage == %d
rockchip,uboot-logo-on
uboot sha mismatch!
Uboot as second level loader
Warning: U-Boot configured device %s at address %llx,
%s uboot_logo=0x%08x@0x%08lx
baseparameter
%s; fail get baseparameter
%s; fail read baseparameter
base_parameter.mode:%dx%d
failed to display uboot logo
Rockchip UBOOT DRM driver version: %s
logo,uboot
rockchip,rk3399-dsi
rockchip,rk3399-io-voltage-domain
uboot-set
rockchip,rk3399-pmu-io-voltage-domain
RK3399,inno,usb2phy
ERROR: [%s]: dwc3: invalid parameters
ERROR: [%s]: dwc3_uboot_init failed,err=%d!
No valid FDT found - please append one to U-Boot binary, use u-boot-dtb.bin or define CONFIG_OF_EMBED. For sandbox, use -d <file.dtb>
rk3399_io_domain_init
dwc3_uboot_init
rockchip,rk3399-mipi-dsi
rockchip,rk3399-edp
rockchip,rk3399-dw-hdmi
rockchip,rk3399-vop-big
rockchip,rk3399-vop-lit
U-Boot 2014.10-RK3399-06 (May 11 2021 - 18:54:58)
CPU: rk3399
W: Invalid Parameter's tag (0x%08X)!
E: Invalid parameter length(%d)!
Invalid parameter
read parameter fail
mtdparts=
FIRMWARE_VER:
parameter error.
mtdparts
0x00002000@0x00000000(parameter),%s
Write parameter
rockchip,uboot-charge
can't find dts node for uboot-charge
rockchip,uboot-exit-charge-level
capacity == %d, exit_uboot_cap == %d
bat_voltage == %d, exit_uboot_voltage == %d
rockchip,uboot-logo-on
uboot sha mismatch!
Uboot as second level loader
Warning: U-Boot configured device %s at address %llx,
%s uboot_logo=0x%08x@0x%08lx
baseparameter
%s; fail get baseparameter
%s; fail read baseparameter
base_parameter.mode:%dx%d
failed to display uboot logo
Rockchip UBOOT DRM driver version: %s
logo,uboot
rockchip,rk3399-dsi
rockchip,rk3399-io-voltage-domain
uboot-set
rockchip,rk3399-pmu-io-voltage-domain
RK3399,inno,usb2phy
ERROR: [%s]: dwc3: invalid parameters
ERROR: [%s]: dwc3_uboot_init failed,err=%d!
No valid FDT found - please append one to U-Boot binary, use u-boot-dtb.bin or define CONFIG_OF_EMBED. For sandbox, use -d <file.dtb>
rk3399_io_domain_init
dwc3_uboot_init
rockchip,rk3399-mipi-dsi
rockchip,rk3399-edp
rockchip,rk3399-dw-hdmi
rockchip,rk3399-vop-big
rockchip,rk3399-vop-lit
U-Boot 2014.10-RK3399-06 (May 11 2021 - 18:54:58)
CPU: rk3399
W: Invalid Parameter's tag (0x%08X)!
E: Invalid parameter length(%d)!
Invalid parameter
read parameter fail
mtdparts=
FIRMWARE_VER:
parameter error.
mtdparts
0x00002000@0x00000000(parameter),%s
Write parameter
rockchip,uboot-charge
can't find dts node for uboot-charge
rockchip,uboot-exit-charge-level
capacity == %d, exit_uboot_cap == %d
bat_voltage == %d, exit_uboot_voltage == %d
rockchip,uboot-logo-on
uboot sha mismatch!
Uboot as second level loader
Warning: U-Boot configured device %s at address %llx,
%s uboot_logo=0x%08x@0x%08lx
baseparameter
%s; fail get baseparameter
%s; fail read baseparameter
base_parameter.mode:%dx%d
failed to display uboot logo
Rockchip UBOOT DRM driver version: %s
logo,uboot
rockchip,rk3399-dsi
rockchip,rk3399-io-voltage-domain
uboot-set
rockchip,rk3399-pmu-io-voltage-domain
RK3399,inno,usb2phy
ERROR: [%s]: dwc3: invalid parameters
ERROR: [%s]: dwc3_uboot_init failed,err=%d!
No valid FDT found - please append one to U-Boot binary, use u-boot-dtb.bin or define CONFIG_OF_EMBED. For sandbox, use -d <file.dtb>
rk3399_io_domain_init
dwc3_uboot_init
rockchip,rk3399-mipi-dsi
rockchip,rk3399-edp
rockchip,rk3399-dw-hdmi
rockchip,rk3399-vop-big
rockchip,rk3399-vop-lit
U-Boot 2014.10-RK3399-06 (May 11 2021 - 18:54:58)
CPU: rk3399
W: Invalid Parameter's tag (0x%08X)!
E: Invalid parameter length(%d)!
Invalid parameter
read parameter fail
mtdparts=
FIRMWARE_VER:
parameter error.
mtdparts
0x00002000@0x00000000(parameter),%s
Write parameter
rockchip,uboot-charge
can't find dts node for uboot-charge
rockchip,uboot-exit-charge-level
capacity == %d, exit_uboot_cap == %d
bat_voltage == %d, exit_uboot_voltage == %d
rockchip,uboot-logo-on
uboot sha mismatch!
Uboot as second level loader
Warning: U-Boot configured device %s at address %llx,
%s uboot_logo=0x%08x@0x%08lx
baseparameter
%s; fail get baseparameter
%s; fail read baseparameter
base_parameter.mode:%dx%d
failed to display uboot logo
Rockchip UBOOT DRM driver version: %s
logo,uboot
rockchip,rk3399-dsi
rockchip,rk3399-io-voltage-domain
uboot-set
rockchip,rk3399-pmu-io-voltage-domain
RK3399,inno,usb2phy
ERROR: [%s]: dwc3: invalid parameters
ERROR: [%s]: dwc3_uboot_init failed,err=%d!
No valid FDT found - please append one to U-Boot binary, use u-boot-dtb.bin or define CONFIG_OF_EMBED. For sandbox, use -d <file.dtb>
rk3399_flash_l2_b
INFO:    RK3399 the wake up information:
INFO:    rk3399_dram_status.timing_config:
INFO:    rk3399_dram_status.drv_odt_lp_cfg:
unexpected parameters
uboot_storedata_rpmb.ta
uboot_storedata_efuse.ta
gpd.tee.firmware.implementation.version
gpd.tee.firmware.implementation.binaryversion
gpd.tee.firmware.manufacturer
rk3399_flash_l2_b
INFO:    RK3399 the wake up information:
INFO:    rk3399_dram_status.timing_config:
INFO:    rk3399_dram_status.drv_odt_lp_cfg:
unexpected parameters
uboot_storedata_rpmb.ta
uboot_storedata_efuse.ta
gpd.tee.firmware.implementation.version
gpd.tee.firmware.implementation.binaryversion
gpd.tee.firmware.manufacturer

```
## Pictures
<img src="imgs/IMG_20261218_173030556_HDR.jpg"><br>
<img src="imgs/IMG_20261218_173115397_HDR.jpg"><br>
<img src="imgs/IMG_20261218_173721409_HDR.jpg"><br>
<img src="imgs/IMG_20261218_173733961_HDR.jpg"><br>
<img src="imgs/IMG_20261218_173903098_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174043701_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174050471_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174054413_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174103120_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174112392_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174114398_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174130331_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174145921_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174148350_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174158987_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174202972_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174206981_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174208803_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174211275_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174213679_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174223787_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174230489_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174234857_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174237925_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174244787_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174305540_HDR.jpg"><br>
<img src="imgs/IMG_20261218_174308845_HDR.jpg"><br>
<img src="imgs/IMG_20261218_195611122_HDR.jpg"><br>
<img src="imgs/IMG_20261218_195615587_HDR.jpg"><br>
<img src="imgs/IMG_20261220_133909550_HDR.jpg"><br>
<img src="imgs/IMG_20261220_133938755_HDR.jpg"><br>
<img src="imgs/IMG_20261220_134025698_HDR.jpg"><br>
<img src="imgs/IMG_20261220_134050585_HDR.jpg"><br>
<img src="imgs/IMG_20261220_134114037_HDR.jpg"><br>
