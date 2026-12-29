# Linksys EA6900 v1 — OpenWrt and support for the 4360 radio

> **Status: in OpenWrt main since 2026-12-03** ([openwrt/openwrt#26316](https://github.com/openwrt/openwrt/pull/26316),
> 5d7eac1ff6 and 94372472e8, merged by Robert Marko), so snapshot builds made after that include it; not in a
> release yet. Wi-Fi is still experimental (see *Wi-Fi*).
> **Installing, recovery and the hardware are on the OpenWrt wiki:
> [Linksys EA6900 v1](https://openwrt.org/toh/linksys/ea6900_v1).** This page holds what is not there: the
> Wi-Fi and the build kits, and a few extra notes.
> Tested on one EA6900 v1 that was converted to the **Asus-style (XVortex) CFE** and ran DD-WRT
> before. Units with the stock Linksys CFE (dual boot) are not tested.
> **nvram:** to clear `partialboots`, OpenWrt runs an `nvram commit` on every boot of this router. Read
> [the NVRAM warning](../README.md#warning-nvram-commit-can-leave-the-router-without-ethernet) before upgrading;
> the fix, [openwrt/openwrt#26981](https://github.com/openwrt/openwrt/pull/26981), is in OpenWrt main since 2026-12-12
> (601457984e): build from that main or later.
> **No wireless in stock OpenWrt.** Both radios work with an experimental driver, b43-next, that is not in
> OpenWrt yet (see *Wi-Fi*).
> **EA6900 v1 only.** The EA6900 v2 is a different router (MediaTek MT7621) and needs other firmware.

## Wi-Fi

Both radios (BCM4360, AC-PHY) run with Alessio Ferri's [b43-next](https://github.com/aleferri/b43-next), which is
not in OpenWrt yet ([openwrt/openwrt#26717](https://github.com/openwrt/openwrt/pull/26717)). Stock OpenWrt's b43
stops at `b43-phy0 ERROR: FOUND UNSUPPORTED PHY (Analog 12, Type 11 (AC))`, and brcmfmac does not support this chip
either. To build it: OpenWrt main of 2026-12-03 or later, which has the board, with the
[b43-next kit](../b43-next-build-kit/); add the [FA kit](../bcm53xx-performance-kit/) for the flow accelerator. The
FA kit also switches irqbalance on, and its README has an optional layout for the Wi-Fi and Ethernet interrupts.

Before b43-next, the EA6900 ran b43-next's predecessor, [aleferri/b43-ac-wip](https://github.com/aleferri/b43-ac-wip):
with a WRX36 as the client and a wired LAN host, TCP, a 3-hour soak (a client on each band, 2026-11-05) gave
2.4 GHz HT20 (3 streams) about 134 down / 148 up and 5 GHz VHT80 about 440 down / 394 up Mbit/s, without
errors. Our patches for b43-ac-wip, all merged there, and the kit that built that image are in git history:
[b43-ac/ at 64e27ce](https://github.com/egc112/Broadcom/tree/64e27ce/linksys-ea6900/b43-ac) (with its PROVENANCE.md) and
[build-kit/ at d07f0a7](https://github.com/egc112/Broadcom/tree/d07f0a7/linksys-ea6900/build-kit).

## Building

The EA6900 is in OpenWrt main since 2026-12-03, so no patch is needed:

1. A build tree of OpenWrt main of 2026-12-03 (94372472e8) or later.
2. `make menuconfig`: Target System **Broadcom BCM47xx/53xx (ARM)**, Subtarget **Generic**,
   Target Profile **Linksys EA6900**. Add LuCI and anything else you want (the
   [FA kit](../bcm53xx-performance-kit/) adds irqbalance and switches it on).
3. `make -j$(nproc)`. The images are in `bin/targets/bcm53xx/generic/`:
   `openwrt-bcm53xx-generic-linksys_ea6900-squashfs.trx` (install, upgrade and recovery) and `-initramfs.trx`
   (runs from memory, only for testing).

For Wi-Fi and the flow accelerator, apply the [b43-next kit](../b43-next-build-kit/) and the
[FA kit](../bcm53xx-performance-kit/) first, on OpenWrt main 601457984e (2026-12-12) or later. The stand-alone
`patches/EA6900.patch` that used to be here, from before the board went into OpenWrt, is in git history
([c5c604c](https://github.com/egc112/Broadcom/tree/c5c604c/linksys-ea6900/patches)).

## Installing from the CFE's recovery page

With the XVortex CFE, upload `squashfs.trx` directly. There is no need for the `initramfs.trx` first:

1. Give the PC a fixed address in the range of the CFE, for example 192.168.1.10 / 255.255.255.0, and connect it to
   LAN port 1. The CFE listens on the address in nvram `lan_ipaddr`, which after DD-WRT is usually your last DD-WRT
   LAN address and not always 192.168.1.1. Check it first with `nvram get lan_ipaddr`.
2. Switch the router off, hold Reset, switch it on and keep holding until the logo goes off (8-12 seconds). Never hold
   WPS while switching on: that clears the nvram.
3. Open `http://<lan_ipaddr>` (http, not https) in a private (incognito) browser window and upload
   `openwrt-bcm53xx-generic-linksys_ea6900-squashfs.trx`. If it stays at "uploading", nothing was written: try another
   browser.
4. Leave the router alone for 10 minutes: the first start prepares the rest of the flash.
5. Set the PC back to DHCP and open `http://192.168.1.1`, user root, no password.

**Do not upgrade from a running `initramfs.trx` with LuCI or `sysupgrade`.** It has worked here once, but on an
EA6700 it left the router unreachable, twice. The upgrade script does not check that it runs from an initramfs, and can
then overwrite the whole firmware with only a kernel. If you are in the initramfs, copy the `squashfs.trx` to `/tmp` and
write it with `mtd -r write /tmp/<file> firmware`.
An upgrade from an installed OpenWrt is not affected.

## Extra notes

Details that are not on the wiki page. The full install guide as it was here, before the wiki page, is in git
history ([b4a8084](https://github.com/egc112/Broadcom/blob/b4a8084/linksys-ea6900/README.md)).

**Hardware, for developers.**

| | |
|---|---|
| FCC / IC ID | Q87-EA6900 / 3839A-EA6900 |
| SoC | Broadcom BCM4708A0 (chip 53010 rev 0), 800 MHz, 2 cores |
| Switch | BCM53011 (rev 3): WAN on port 0, LAN 1–4 on ports 1–4; the CPU on port 8, so the switch hangs off `eth2` (not `eth0`); why port 8: [new-device-support.md](../new-device-support.md#the-dts-switch-on-cpu-port-8) |
| Wireless | **two BCM4360** (AC-PHY, 3x3): 2.4 GHz (nvram `0:devid=0x43A1`) and 5 GHz (`1:devid=0x43A2`), both PCI 14e4:4360, no SPROM: the calibration is in nvram |
| Front ends | external power amplifiers: 3× Skyworks SE2623L (2.4 GHz), 3× Skyworks SE5003L1 (5 GHz) ([SmallNetBuilder](https://www.smallnetbuilder.com/wireless/wireless-reviews/linksys-ea6900-wireless-ac-router-smart-wi-fi-dual-band-ac1900-reviewed/)) |
| USB | port 1 = USB 3.0 (VBUS on GPIO 9), port 2 = USB 2.0 (VBUS on GPIO 10) |
| LEDs | one white Linksys logo LED with **two** drivers: GPIO 6 (active low) and GPIO 8 (active high); the port LEDs belong to the switch |
| Buttons | WPS = GPIO 7, Reset = GPIO 11 (both active low) |
| MACs (nvram) | LAN = `et0macaddr`, WAN = `wan_hwaddr` (= LAN + 1), 2.4 GHz = `0:macaddr`, 5 GHz = `1:macaddr` |

The GPIOs come from the CFE's default nvram (`gpio7=wps_button`, `reset_gpio=11`, `gpio9=usbport1`,
`gpio10=usbport2`) and from testing on the router. DD-WRT also drives GPIO 0, 1 and 2, but no
visible function was found; OpenWrt leaves them alone.

**Replacing the stock CFE** (not covered here; see the guide by Crashman and egc in the
[DD-WRT forum](https://forum.dd-wrt.com/phpBB2/viewtopic.php?t=291230), credits: @Xvortex, @Cybrnook, @Crashman,
@RMerlin). In short: dump the stock CFE and nvram, put your own `et0macaddr`, `0:macaddr`, `1:macaddr` and
`secret_code` (WPS PIN) into the Xvortex CFE with CFEEdit, and write it to `mtd0`. Check on DD-WRT:
`nvram get nvram_space` gives `65536`, and `cat /proc/mtd` shows a single `linux` partition (no `linux2`). With
this CFE OpenWrt sees one firmware partition from 0x200000 to the end of flash (126 MiB), so the overlay gets
about 92 MiB.

**Dumping the running DD-WRT image** as the way back: read the TRX length from bytes 4–7 of `/dev/mtd2` (little
endian), then `dd if=/dev/mtd2 bs=131072 count=<length/131072, rounded up>` and cut the file to that length.
Check it with `otrx check` from an OpenWrt build tree before you rely on it.

**Backing up the devinfo area** after installing OpenWrt (it is `mtd2` there; it holds the factory radio
calibration, your serial number and WPS PIN):

```sh
dd if=/dev/mtd2 of=/tmp/mtd2-devinfo.bin bs=131072
```

**The mini CFE's address unknown?** Give the computer a wide netmask (for example 192.168.0.2 / 255.255.0.0),
enter the mini CFE and run an ARP scan of that range (`nmap -sn 192.168.0.0/16` or `arp-scan`; not tested yet).
A normal ping scan only reaches the computer's own subnet.

**Stock Linksys CFE (untested):** the stock layout keeps two images of about 31 MiB each in the first 64 MiB of
flash, at 0x200000 and 0x2100000 (see the [DD-WRT wiki](https://wiki.dd-wrt.com/wiki/Linksys_EA6900); the upper
64 MiB is not used by the stock firmware). The device tree has no fixed partitions, so OpenWrt's partition parser
finds both images and uses the one that `bootpartition` points to. The stock CFE counts incomplete boots in nvram
(`partialboots`, `maxpartialboots`, default 3); DD-WRT resets the counter on every boot, and OpenWrt main does too
since 2026-12-03 (94372472e8, as on the EA9200). Reports are welcome.

**Do not `rmmod` the USB host drivers** on this kernel: on the test unit that hung the router, which then
rebooted.

## Reporting problems

Open an issue with the output of `dmesg`, `cat /proc/mtd`, `logread | tail -100`, and for USB
`cat /sys/kernel/debug/usb/xhci/18023000.usb/ports/port01/portsc`.

## Credits

* The GPIO and switch facts come from the EA6900's own CFE nvram, DD-WRT's open source tree
  (`ledconfig.c`, `resetbutton.c`, `sysinit*.c`, `rc/mtd.c`) and testing on the router.
* The device tree builds on OpenWrt's bcm53xx support (EA6500 v2, EA9200, RT-AC68U, R6400 v1) and on
  Rosen Penev's USB VBUS regulator patches (371–373).

## License

GPL-2.0-or-later (the device tree is GPL-2.0-or-later OR MIT, like the other BCM5301X device trees).
