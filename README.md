# Broadcom BCM4708/BCM4709 (bcm53xx) — patches and files

Patches and files for Broadcom BCM53xx ARM routers running OpenWrt, e.g. the Netgear R6400 and the Linksys EA6900.

| Folder | What |
|---|---|
| [linksys-ea6900](linksys-ea6900/) | **OpenWrt for the Linksys EA6900 v1** (with the Asus-style XVortex CFE): install from DD-WRT, recovery, patches for an own build. The board is in OpenWrt main since 2026-12-03 ([openwrt/openwrt#26316](https://github.com/openwrt/openwrt/pull/26316)); its Wi-Fi needs the [b43-next kit](b43-next-build-kit/). |
| | **Two build kits** for OpenWrt main, test versions of 2026-11-23 to 2026-12-12. Apply them in the order of their numbers; they work without each other. Kit 0, the `nvram commit` fix, is gone: it is in OpenWrt main since 2026-12-12 ([openwrt/openwrt#26981](https://github.com/openwrt/openwrt/pull/26981), 601457984e), so build from that main or later ([the last version with kit 0](https://github.com/egc112/Broadcom/tree/5f2f9ab/nvram-fix-kit)). Kit 1, the EA6900 board, is gone: the board is in OpenWrt main since 2026-12-03, so the kits need main of that day or later, the FA kit main with Linux 6.18.67 (8966964a68) ([the last version with kit 1](https://github.com/egc112/Broadcom/tree/c5c604c)). |
| [b43-next-build-kit](b43-next-build-kit/) | **2: b43-next as the Wi-Fi driver** for the R6400 v1/v2, the R6700 v1/v3, the R7000, the EA6700 and the EA6900 ([b43-next](https://github.com/aleferri/b43-next), BCM4331 + BCM4360): openwrt/openwrt#26717 + the device selection; replaces the EA6900 build kit and the [b43-80211n patch series](https://github.com/egc112/Broadcom/tree/3707550/b43-80211n) (removed; rc15 images: [release](../../releases/tag/b43-80211n-rc15)). |
| [bcm53xx-performance-kit](bcm53xx-performance-kit/) | **3: the FA kit, the hardware flow accelerator for all bcm53xx (Northstar) boards**: openwrt/openwrt#26789 (CPU port 8, the FA driver, 2 Gbit/s on port 8) + port 5 and the tag for all boards + PPPoE kept in software + irqbalance and RPS for Wi-Fi. Tested on the EA6900 and the R6400 v1/v2; **read its bricking warning first**. To use the FA: both flow offloading options on, then **reboot**. |
| [flash-layout.md](flash-layout.md) | **Flash layout and free space** on the EA6900, R6400 v1/v2 and R7000, measured: why the R7000 gets only 32 MiB of its 128 MiB NAND, and three ways to free the rest; our choice, the R7000 large-image layout (UBI up to ~85 MiB, `board_data` kept), with its patch and procedure (not yet flashed) |
| [new-device-support.md](new-device-support.md) | **How to get a Broadcom Northstar router supported in OpenWrt**: the board (DTS on CPU port 8), Wi-Fi with b43-next and the flow accelerator (port 5), with the Linksys EA6900 as the worked example |
| [northstar-fa](northstar-fa/) | **Research: the hardware flow accelerator (FA)** in BCM4708/BCM4709/BCM47094 routers under OpenWrt: what it is, how to check whether your router has one, measurements (941 Mbit/s NAT at 0 % CPU on the EA6900). To try it: the [FA kit](bcm53xx-performance-kit/). |

What it adds up to: [measured best-case figures for the R6400 v2](r6400-v2-showcase.md), wired and Wi-Fi, from 802.11g at about 10 Mbit/s to 941 Mbit/s at 1 % CPU.

## ASUS RT-AC68U image: which routers

OpenWrt builds the `asus_rt-ac68u` image for the **RT-AC68U, the RT-AC66U B1 and the RT-AC68W**, and it also runs on
the **RT-AC1900P**. I don't have any of them, so the image is untested by me.

**RT-AC1900P** (two cores at 1.4 GHz, 256 MB RAM, 128 MB flash, two BCM4360 radios): a user runs the `squashfs.trx` image
of the 23 December release on it, installed from the ASUS mini CFE web page (2026-12-29). Both radios work with b43-next,
at about the same speed as with DD-WRT and FreshTomato according to the user, and the WAN port and a LAN port link at
1 Gbit/s. USB 3.0 and the LEDs work too (2026-12-31). The LAN ports have the right numbers. Not reported yet: the buttons.
OpenWrt shows the router as "Asus RT-AC68U (BCM4708)"; the [b43-next kit](b43-next-build-kit/) has an image with its own name
since 2026-12-31, `asus_rt-ac1900p`, which nobody has run yet. Upload `squashfs.trx` directly: the CFE did not accept the `initramfs.trx` image. Coming from DD-WRT,
clear the NVRAM on the CFE's page, because its Wi-Fi power values stay there otherwise.

The image's device tree is written for the BCM4708, but it also runs on units with the newer chips: an RT-AC66U B1 with
a BCM47094 runs it ([#1](https://github.com/egc112/Broadcom/issues/1)), and flatstik tests b43-next on both of its radios
([aleferri/b43-next#99](https://github.com/aleferri/b43-next/pull/99)). The kernel's own
BCM4709 and BCM47094 device trees differ from the BCM4708 one in the serial console's clock and, on the BCM47094, in the
USB 3 PHY, so on such a unit the serial console and USB 3 may not work right. On the RT-AC1900P above, USB 3.0 does work.

Other variants, such as the RT-AC68P and the other RT-AC68U hardware revisions, are not in OpenWrt's
list. Those with a BCM4708, BCM4709 or BCM47094 and two BCM4360 radios are the same kind of hardware and will probably
work, but that is untested with this image. One report so far: an RT-AC68U V3 (BCM47094, two BCM4360 radios, front-end
control 6) runs b43-next on both radios, on its owner's own build rather than this image
([aleferri/b43-next#122](https://github.com/aleferri/b43-next/issues/122)).

**Check before you flash:** this image only runs on a Broadcom BCM4708, BCM4709 or BCM47094 (ARMv7, Cortex-A9). On the
stock firmware, `cat /proc/cpuinfo` must show `ARMv7` / `CPU architecture: 7`. Later ASUS revisions on a different
Broadcom platform show ARMv8 and cannot run this image. Make sure you can recover the router (the ASUS mini CFE web
recovery) before you try.

## Netgear R6700 v3

The **R6700 v3** is an R6400 v2 with another board ID (`U12H332T77_NETGEAR`).
It needs its own `.chk` file for the first flash, `netgear_r6700-v3-squashfs.chk`, because the stock firmware checks the
board ID; the [b43-next kit](b43-next-build-kit/) builds it since 2026-12-29. The first image, of 28 December, shows the
router as "Netgear R6400 V2"; images from the kit now show "Netgear R6700 V3". A user installed it from the stock firmware's
update page (2026-12-29) and upgraded it from OpenWrt to the 31 December release: the WAN port works, the LAN ports have the
right numbers, both radios work with b43-next, and so do USB 3.0 and the LEDs. Not reported yet: the buttons and the long-term
stability. The R6700 **v1** is a different router,
the R7000 without its USB 2 port: the kit has an image for it since 2026-12-31, `netgear_r6700-v1-squashfs.chk` (board ID
`U12H270T10_NETGEAR`). A user installed the one of the 31 December release from the stock firmware's update page: both radios,
the WAN port, the LAN ports (with the right numbers), USB 3.0 and the LEDs work. That image shows the router as an R7000; images
from the kit now show "Netgear R6700 V1". Not reported yet: the buttons and the long-term stability.

## Linksys EA6700

The **EA6700** (BCM4708 with two cores at 800 MHz, 256 MB RAM, 128 MB flash, BCM4331 and BCM4360 radios) is not in OpenWrt.
The [b43-next kit](b43-next-build-kit/) builds an image for it since 2026-12-29. A user runs it on a router with the
Asus-style XVortex CFE: the WAN port, the LAN ports (with the right numbers), both USB ports, the logo LED, the Reset and
WPS buttons, WPA3 and an upgrade from OpenWrt with the settings kept work (2026-12-31). Not reported yet: the Wi-Fi speed and range and the long-term stability.

Upload `linksys_ea6700-squashfs.trx` **directly on the CFE's recovery page**. Do not install the `initramfs.trx` first: with
that step in between, this router was not reachable afterwards, twice. The image is for flash with 8-bit ECC; with FreshTomato
or DD-WRT, `dmesg | grep -i ecc` shows the level. Do not use the EA6900 image, because its WAN and LAN ports are the other way round. The switch is
revision 2, so this router has no [flow accelerator](northstar-fa/).

## Warning: `nvram commit` can leave the router without Ethernet

OpenWrt's `nvram` tool (`package/utils/nvram`, current main) sometimes writes an NVRAM partition that the kernel
rejects at the next boot. The kernel's NVRAM driver then fails (`brcm_nvram ... probe ... failed with error -22`
in `dmesg`), the switch waits for it forever (`deferred probe pending`), and the router comes up **without any
Ethernet port, WAN and LAN alike**. Wi-Fi still works, if it is set up.

It happens when the NVRAM data ends exactly on a 4-byte boundary, so roughly one `nvram commit` in four, depending
on what was set or unset: the tool then gives the data a length that includes 4 bytes it left at `0xff` instead of
zeroing them. Seen on our R7000 on 2026-11-27 (OpenWrt main 15df7fcd24); any bcm53xx router that takes its MAC
addresses from NVRAM can be hit.

The tool has written this length since 2009; kernels before Linux 6.18.61, 6.12.117 and 6.6.163 simply accepted it.
Those stable kernels check it more strictly (Linux a67e2c323a47, a correct fix of an out-of-bounds read). So a
router whose NVRAM already has the bad layout from an earlier commit can lose Ethernet right after a sysupgrade to
such a kernel, without any new commit. And not only manual commits count: OpenWrt's `nvram-bcm53xx.init` commits on
every boot on the Linksys EA9200 and Panamera and the ASUS RT-AC3100, RT-AC5300, RT-AC88U and RT-AC3200 (and on the
EA6900, in OpenWrt main since 2026-12-03). **Check the partition before you upgrade** to a newer image, with the commands below.

The fix for the tool, [openwrt/openwrt#26981](https://github.com/openwrt/openwrt/pull/26981), is in OpenWrt main since
2026-12-12 (601457984e); images built from an older main do not have it. For an own build on an older main, apply
the [nvram fix kit](https://github.com/egc112/Broadcom/tree/5f2f9ab/nvram-fix-kit) first.

**Before you reboot after an `nvram commit`, and before a sysupgrade**, check the partition (busybox, on the router
itself):

```sh
mtd=/dev/$(grep '"nvram"' /proc/mtd | cut -d: -f1)
len=$(hexdump -s 4 -n 4 -e '1/4 "%u"' $mtd)
hexdump -s $((len - 4)) -n 4 -e '4/1 "%02x" "\n"' $mtd
```

Any output other than `ffffffff` is fine: `00000000`, or a byte of the last entry followed by `000000`.

`ffffffff` means the bad layout: do **not** reboot. Add a harmless entry of 9 bytes, which moves the end off the
4-byte boundary, commit once more and check again:

```sh
nvram set fixpad=1     # if fixpad is already set: nvram unset fixpad
nvram commit
```

**Already rebooted and no Ethernet?** Connect over Wi-Fi (the router's own SSID, then `ssh root@192.168.1.1`), add
the entry and commit as above, check, then reboot. Do not try to re-bind the NVRAM driver at runtime: on our R7000
that broke NAND access until a power cycle.

Questions and test reports: please open an issue.
