## my hardware::
```hardware
admin@kitchen-linux:~$ sudo lshw
kitchen-linux               
    description: Computer
    product: Rockchip RK3399 Evaluation Board v3 (Android) LPDDR4
    width: 64 bits
    capabilities: smp cp15_barrier setend swp
  *-core
       description: Motherboard
       physical id: 0
     *-cpu:0
          description: CPU
          product: cpu-map
          physical id: 0
          bus info: cpu@0
          size: 600MHz
          capacity: 1416MHz
          capabilities: fp asimd evtstrm aes pmull sha1 sha2 crc32 cpufreq
     *-cpu:1
          description: CPU
          product: cpu
          physical id: 1
          bus info: cpu@1
          size: 600MHz
          capacity: 1416MHz
          capabilities: fp asimd evtstrm aes pmull sha1 sha2 crc32 cpufreq
     *-cpu:2
          description: CPU
          product: cpu
          physical id: 2
          bus info: cpu@2
          size: 600MHz
          capacity: 1416MHz
          capabilities: fp asimd evtstrm aes pmull sha1 sha2 crc32 cpufreq
     *-cpu:3
          description: CPU
          product: cpu
          physical id: 3
          bus info: cpu@3
          size: 600MHz
          capacity: 1416MHz
          capabilities: fp asimd evtstrm aes pmull sha1 sha2 crc32 cpufreq
     *-cpu:4
          description: CPU
          product: cpu
          physical id: 4
          bus info: cpu@4
          size: 408MHz
          capacity: 1800MHz
          capabilities: fp asimd evtstrm aes pmull sha1 sha2 crc32 cpufreq
     *-cpu:5
          description: CPU
          product: cpu
          physical id: 5
          bus info: cpu@5
          size: 408MHz
          capacity: 1800MHz
          capabilities: fp asimd evtstrm aes pmull sha1 sha2 crc32 cpufreq
     *-cpu:6 DISABLED
          description: CPU
          product: cpu
          physical id: 6
          bus info: cpu@6
     *-cpu:7 DISABLED
          description: CPU
          product: idle-states
          physical id: 7
          bus info: cpu@7
     *-memory
          description: System memory
          physical id: 8
          size: 3844MiB
  *-mmc0
       description: MMC Host
       physical id: 1
       logical name: mmc0
     *-device
          description: SD Card
          product: SR64G
          vendor: SanDisk
          physical id: 0
          logical name: /dev/mmcblk0
          version: 8.6
          date: 12/2024
          serial: 3922443671
          size: 59GiB (63GB)
          capabilities: sd partitioned partitioned:dos
          configuration: logicalsectorsize=512 sectorsize=512 signature=a4f094e3
        *-volume
             description: EXT4 volume
             vendor: Linux
             physical id: 1
             logical name: /dev/mmcblk0p1
             logical name: /
             version: 1.0
             serial: 1e68f298-54e3-41a4-9cf2-3b121425de01
             size: 59GiB
             capacity: 59GiB
             capabilities: primary journaled extended_attributes large_files huge_files dir_nlink recover 64bit extents ext4 ext2 initialized
             configuration: created=2026-12-19 05:41:31 filesystem=ext4 label=kitchen-root lastmountpoint=/ modified=2026-12-21 00:23:02 mount.fstype=ext4 mount.options=rw,noatime,data=ordered mounted=2026-12-21 00:23:02 state=mounted
  *-mmc1
       description: MMC Host
       physical id: 2
       logical name: mmc1
     *-device
          description: SD/MMC Device
          product: BJTD4R
          vendor: Unknown (21)
          physical id: 0
          logical name: /dev/mmcblk1
          date: 12/2019
          serial: 4167286934
          size: 31268536320
          capabilities: mmc
          configuration: logicalsectorsize=512 sectorsize=512
  *-mmc2
       description: MMC Host
       physical id: 3
       logical name: mmc2
     *-device
          description: SDIO Device
          physical id: 0
          bus info: mmc@2:0001
          serial: 0
          capabilities: sdio
        *-interface:0
             product: 43455
             vendor: Broadcom
             physical id: 1
             bus info: mmc@2:0001:1
             logical name: mmc2:0001:1
        *-interface:1
             product: 43455
             vendor: Broadcom
             physical id: 2
             bus info: mmc@2:0001:2
             logical name: mmc2:0001:2
        *-bt
             description: BlueTooth interface
             product: 43455
             vendor: Broadcom
             physical id: 3
             bus info: mmc@2:0001:3
             logical name: mmc2:0001:3
             capabilities: wireless bluetooth
             configuration: wireless=BlueTooth
  *-sound:0
       description: rockchiprt5640c
       physical id: 4
       logical name: card0
       logical name: /dev/snd/controlC0
       logical name: /dev/snd/pcmC0D0c
       logical name: /dev/snd/pcmC0D0p
  *-sound:1
       description: rockchiphdmi
       physical id: 5
       logical name: card1
       logical name: /dev/snd/controlC1
       logical name: /dev/snd/pcmC1D0p
  *-graphics
       physical id: 6
       logical name: /dev/fb0
       capabilities: fb
       configuration: depth=32 resolution=1920,1080
  *-input:0
       product: rk_headset
       physical id: 7
       logical name: input0
       logical name: /dev/input/event0
  *-input:1
       product: rk29-keypad
       physical id: 8
       logical name: input1
       logical name: /dev/input/event1
       capabilities: platform
  *-input:2
       product: ILITEK ILITEK-TP
       physical id: 9
       logical name: input2
       logical name: /dev/input/event2
       capabilities: usb
  *-input:3
       product: Gaming KB Gaming KB
       physical id: a
       logical name: input4
       logical name: /dev/input/event3
       logical name: input4::capslock
       logical name: input4::numlock
       logical name: input4::scrolllock
       capabilities: usb
  *-input:4
       product: Gaming KB Gaming KB
       physical id: b
       logical name: input5
       logical name: /dev/input/event4
       capabilities: usb
  *-network
       description: Ethernet interface
       physical id: c
       logical name: eth0
       serial: 6e:fe:d6:f2:2f:d2
       size: 1Gbit/s
       capacity: 1Gbit/s
       capabilities: ethernet physical tp aui bnc mii fibre 10bt 10bt-fd 100bt 100bt-fd 1000bt 1000bt-fd autonegotiation
       configuration: autonegotiation=on broadcast=yes driver=st_gmac driverversion=March_2013 duplex=full ip=192.168.1.46 link=yes multicast=yes port=MII speed=1Gbit/s
admin@kitchen-linux:~$ lsusb 
Bus 007 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 006 Device 001: ID 1d6b:0003 Linux Foundation 3.0 root hub
Bus 004 Device 002: ID 04e2:1414 Exar Corp. XR21V1414 4-channel UART
Bus 004 Device 001: ID 1d6b:0001 Linux Foundation 1.1 root hub
Bus 002 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 003 Device 001: ID 1d6b:0001 Linux Foundation 1.1 root hub
Bus 001 Device 004: ID 04f3:152e Elan Microelectronics Corp. Gaming KB
Bus 001 Device 003: ID 222a:0001 ILI Technology Corp. Multi-Touch Screen
Bus 001 Device 002: ID 05e3:0608 Genesys Logic, Inc. Hub
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
```
