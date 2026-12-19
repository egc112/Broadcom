# Flash layout and free space on the Northstar test routers

How much room OpenWrt gets on the 128 MiB NAND of each of our test routers, measured on our own units, why
the R7000 gets only a quarter of it, and what the boot loader changes on the EA6900. All four run OpenWrt main
with the kernel's `bcm47xxpart` partition parser (the device trees have no fixed partitions).

| Router | Firmware area | UBI | Free in the overlay |
|---|---|---|---|
| Linksys EA6900, XVortex CFE | 126 MiB | 122 MiB | 90.9 MiB |
| Linksys EA6900, stock CFE (derived, not measured) | 31 or 95 MiB | 27 or 91 MiB | ~11 or ~60 MiB |
| Netgear R6400 v1 | 112 MiB | 108 MiB | 78.2 MiB |
| Netgear R6400 v2 | 112 MiB | 108 MiB | 78.7 MiB |
| Netgear R7000 | **32 MiB** | 28 MiB | ~12 MiB |

The firmware area holds the kernel (4 MiB) and the UBI device, whose `rootfs_data` volume is the overlay. Measured
with:

```sh
cat /proc/mtd
dmesg | grep -A20 bcm47xxpart
ubinfo -a
df -h /overlay
```

## How bcm47xxpart decides

`bcm47xxpart` scans the flash for known magics. The firmware partition starts at the first TRX image and ends where
the next known block starts: on the Netgears that is the vendor's `board_data`, followed by `POT` and `ML`. These
vendor areas are mapped read-only. So the size of the firmware area depends on where the vendor put `board_data`.

## Linksys EA6900: XVortex CFE versus the stock Linksys CFE

How much flash OpenWrt gets on the EA6900 depends on the boot loader. Both CFEs use the same first 2 MiB:

| Area | Range | Size |
|---|---|---|
| boot (CFE) | 0x0000000-0x0080000 | 512 KiB |
| nvram | 0x0080000-0x0180000 | 1 MiB |
| devinfo (factory radio calibration, never erase) | 0x0180000-0x0200000 | 512 KiB |

### XVortex (Asus-style) CFE: 126 MiB, measured

| Area | Range | Size |
|---|---|---|
| **firmware** | 0x0200000-0x8000000 | **126 MiB**: kernel 4 MiB + UBI 122 MiB |

The XVortex CFE boots one image, from 0x200000. Our unit (Spansion S34ML01G1) has one TRX image, so
`bcm47xxpart` lets the firmware run to the end of the flash: `rootfs_data` is 105.5 MiB and 90.9 MiB of it is
free. How to replace the stock CFE: [linksys-ea6900](linksys-ea6900/README.md).

### Stock Linksys CFE: 31 or 95 MiB, not measured

The stock CFE is dual boot: it keeps two images of about 31 MiB each, at 0x200000 and 0x2100000 (from the
[DD-WRT wiki](https://wiki.dd-wrt.com/wiki/Linksys_EA6900)), boots the one that nvram `bootpartition` names (0 or 1),
and falls back to the other after `maxpartialboots` (default 3) incomplete boots. The stock firmware does not use the
upper 64 MiB. A firmware upgrade from the stock web interface writes the image into the slot that is not running and
switches `bootpartition` to it.

`bcm47xxpart` ends each partition where the next one it finds starts, or at the end of the flash
(`drivers/mtd/parsers/bcm47xxpart.c`). It finds both images, gives the one `bootpartition` names to OpenWrt as
`firmware` and calls the other `failsafe`. So, assuming nothing else in the upper 64 MiB carries a magic it knows:

| `bootpartition` | OpenWrt's `firmware` | `failsafe` (the other image) |
|---|---|---|
| 0 | 0x0200000-0x2100000 = **31 MiB**: kernel 4 MiB + UBI 27 MiB, roughly 11 MiB free (as the R7000 with 28 MiB) | 0x2100000-0x8000000 |
| 1 | 0x2100000-0x8000000 = **95 MiB**: kernel 4 MiB + UBI 91 MiB, roughly 60 MiB free | 0x0200000-0x2100000 |

Which one a unit gets after installing OpenWrt from the stock web interface depends on which slot was running before.
sysupgrade writes only `firmware`, so the other slot keeps its image and stays the CFE's fallback. That is why
OpenWrt resets `partialboots` on every boot of this router (as DD-WRT does): otherwise three interrupted boots
would bring the old image back. These figures follow from the parser and the wiki's offsets; we have no unit with
the stock CFE to confirm them, and reports are welcome. The image Makefile sets no `IMAGE_SIZE` here either, so a
too-large image in the 31 MiB slot would only be caught when it is flashed.

## Netgear R6400 v1 and v2

Both identical:

| Area | Range | Size |
|---|---|---|
| boot (CFE) | 0x0000000-0x0080000 | 512 KiB |
| nvram | 0x0080000-0x0200000 | 1.5 MiB |
| **firmware** | 0x0200000-0x7200000 | **112 MiB** |
| board_data | 0x7200000-0x7280000 | 512 KiB |
| POT | 0x7280000-0x7a80000 | 1 MiB + 7 MiB |
| ML (6 partitions) | 0x7a80000-0x8000000 | 5.5 MiB |

Winbond W29N01HV on the v2. Netgear put its data at the end of the flash, so nothing limits the firmware area and
the vendor areas stay intact.

## Netgear R7000: 32 MiB

On the R7000 `board_data` sits at 0x2200000, right after a 32 MiB firmware area (0x0200000-0x2200000): 4 MiB kernel
and a 28 MiB UBI, of which about 12 MiB is left for packages. The ~94 MiB after it is mapped read-only and unused.

What that area holds on our unit (read from a full backup):
- `board_data` block 0 (0x2200000): the board ID, the serial number, factory fields and the MPFR record with this
  unit's own radio calibration (`rpcal2g`, `rpcal5gb0`-`rpcal5gb3`; stock firmware and DD-WRT copy them into nvram).
- Two more small records, at 0x2240000 (8 bytes) and 0x25c0000 (12 bytes).
- The rest: leftovers from DD-WRT and erased blocks. Our unit has no `POT` or `ML` magic left; DD-WRT erased them.

### Possible solutions

**1. Make the vendor areas writable.** imathanasia's
[0001-mtd-bcm47xxpart-make-ML-writable.patch](https://github.com/imathanasia/netgear-r7000-modern-openwrt/blob/main/patches/0001-mtd-bcm47xxpart-make-ML-writable.patch)
(layout described in [firmware-layout.md](https://github.com/imathanasia/netgear-r7000-modern-openwrt/blob/main/docs/firmware-layout.md),
proposed as openwrt/openwrt#26759, closed by the author) drops the read-only flag for `board_data`, `POT` and `ML`.
The first image write then erases their magics, after which `bcm47xxpart` sees one firmware area and the UBI grows
to 122 MiB. It works and boots, but it erases:
- `board_data`: the board ID, the serial number and the unit's own radio calibration. OpenWrt does not use the
  calibration today (b43-next ignores `rpcal*`), but after an nvram reset the values are gone for good, and a later
  per-unit power calibration in b43-next would have nothing to read. Back on stock firmware the unit would likely
  miss its serial and region, and a stock upgrade may refuse the board (untested).
- `POT` (power-on time) and `ML` (the stock web interface's language tables): harmless.

Anyone using it: back up the whole flash first, `board_data` at the least.

**2. Keep the vendor data, free the rest as a separate partition.** `bcm47xxpart` keeps the first 4 MiB of
`board_data` (0x2200000-0x2600000, which holds all three records on our unit) read-only and maps 0x2600000-0x8000000
as a new writable partition: 90 MiB raw, about 85 MiB usable in UBI. It is not next to the 28 MiB UBI, so it becomes
a second UBI device: mounted as `/mnt/data`, or as an extroot overlay. Nothing is lost, and the stock firmware can be
flashed back as before. The overlay itself stays at ~12 MiB unless extroot is used.

**3. As 2, but with the overlay on the large area.** OpenWrt's first-boot set-up creates `rootfs_data` on the freed
partition instead of on the 28 MiB UBI, and sysupgrade keeps it there. That gives a large overlay, loses nothing and
keeps the way back to stock. It needs changes to the image and to the sysupgrade path, and whether OpenWrt would
take that upstream is open.

Our preference is 3; 2 is the smaller first step. Neither is started yet.

## No size check at build time

The bcm53xx image Makefile sets no `IMAGE_SIZE` for any of these devices. An image too large for the R7000's 32 MiB
is therefore only caught when it is flashed: sysupgrade writes the kernel and then the UBI part. Whether it refuses
before erasing or stops part-way, leaving the router without a working firmware, we have not tested; the CFE and
`board_data` are not touched either way, so TFTP recovery stays possible. A build-time limit for the R7000 would
catch it before that.
