# Flash layout and free space on the Northstar test routers

How much room OpenWrt gets on the 128 MiB NAND of each of our test routers, measured on our own units, why
the R7000 gets only a quarter of it, and what the boot loader changes on the EA6900. All four run OpenWrt main
with the kernel's `bcm47xxpart` partition parser (the device trees have no fixed partitions).

| Router | Firmware area | UBI | Free in the overlay |
|---|---|---|---|
| Linksys EA6900, XVortex CFE, one slot | 126 MiB | 122 MiB | 90.9 MiB |
| Linksys EA6900, stock CFE (derived, not measured) | 31 or 95 MiB | 27 or 91 MiB | ~11 or ~60 MiB |
| Netgear R6400 v1 | 112 MiB | 108 MiB | 78.2 MiB |
| Netgear R6400 v2 | 112 MiB | 108 MiB | 78.7 MiB |
| Netgear R7000 | **32 MiB** | 28 MiB | ~12 MiB |
| Netgear R7000, [large-image layout](#r7000-large-image-layout-variant-b) (not yet flashed) | 32 MiB (kernel) + 90 MiB | ~85 MiB | (to measure) |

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

### XVortex (Asus-style) CFE with one slot: 126 MiB, measured

| Area | Range | Size |
|---|---|---|
| **firmware** | 0x0200000-0x8000000 | **126 MiB**: kernel 4 MiB + UBI 122 MiB |

The XVortex CFE boots one image, from 0x200000, when nvram has no `bootpartition`. With `bootpartition` in nvram it
uses two slots, like the stock CFE. `nvram get bootpartition` shows which one you have. Holding WPS while switching
the router on clears the whole nvram, and with it this variable.

Our unit (Spansion S34ML01G1) has no `bootpartition` and one TRX image, so
`bcm47xxpart` lets the firmware run to the end of the flash: `rootfs_data` is 105.5 MiB and 90.9 MiB of it is
free. How to replace the stock CFE: [linksys-ea6900](linksys-ea6900/README.md).

An old image in the second slot also limits the space, because `bcm47xxpart` finds it by scanning the flash, whatever
nvram says. An EA6700 with the XVortex CFE, `bootpartition=0` and an old image at 0x1f00000 has a `firmware` of 29 MiB;
the rest of the flash is `failsafe`. So clearing nvram alone should not give OpenWrt the whole flash: the old image has
to go too. We have not tested how to do that safely.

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

**3. As 2, but OpenWrt itself on the large area.** Two ways to do it:
- *3A, only the overlay there.* The root filesystem stays in the 28 MiB UBI, and `rootfs_data` moves to the freed
  partition. That gives a large overlay, but an image you build yourself still has to fit in 32 MiB, so extra
  packages are installed after flashing, not built in.
- *3B, the whole UBI there.* The TRX at 0x200000 holds only the kernel, which is what the CFE boots. The root
  filesystem and the overlay both live in the freed partition. An image you build yourself can then be up to about
  85 MiB, with all its packages built in.

**Our choice is 3B.** Option 1 gives the most room, but it erases `board_data`. That area holds the board ID, the
serial number and this unit's radio calibration, and once it's gone it can't be restored. Option 2 and 3A leave the
image limited to 32 MiB. 3B keeps `board_data`, the CFE and nvram untouched. It also keeps the way back to the
standard layout and to stock (see below), and still frees almost all of the flash for the image itself. It is
described, with its patch, under [R7000 large-image layout (variant B)](#r7000-large-image-layout-variant-b).

## R7000 large-image layout (variant B)

> **Status, 2026-12-20: built and reviewed three times, NOT yet flashed on hardware.** A mistake in the upgrade path
> can leave the router unbootable, so until this section says it is tested: make a full flash backup first, and
> keep CFE TFTP recovery ready (a Netgear stock `.chk` or a standard OpenWrt R7000 `.chk` always works there).

### Layout

The device tree gets fixed partitions instead of `bcm47xxpart`:

| Partition | Range | Size | |
|---|---|---|---|
| `boot` | 0x0000000-0x0080000 | 512 KiB | CFE, read-only, never written |
| `nvram` | 0x0080000-0x0200000 | 1.5 MiB | as today |
| `firmware` | 0x0200000-0x2200000 | 32 MiB | the TRX the CFE boots; with variant B the kernel alone (`linux`) |
| `board_data` | 0x2200000-0x2600000 | 4 MiB | read-only: board ID, serial, radio calibration |
| `data` | 0x2600000-0x8000000 | 90 MiB | the whole UBI: `rootfs` and `rootfs_data`, about 85 MiB usable |

The 4 MiB `board_data` window holds all records found on our unit (see above). Stock firmware's `POT` and `ML`
areas fall inside `data` and are overwritten. Both are harmless: the power-on time and the stock web interface's
language tables.

### How it works

- **The image.** A normal OpenWrt R7000 `.chk` (kernel TRX plus UBI) with one extra UBI volume: `r7000_layout_b`, a
  one-line marker. sysupgrade only takes the variant B path for an image that carries it.
- **sysupgrade on a variant B system.**
  - *Image with the marker:* the UBI goes to `data`, with the settings restored as usual. Then a TRX that holds only
    the kernel is written to `firmware`. The UBI is written first, so a failure there leaves the old kernel and the
    old TRX in place.
  - *Image without the marker:* written whole into `firmware`, exactly as the CFE or a standard system would. That
    is the way back. Settings are not kept on this path, because the old kernel looks for them elsewhere.
  - *Checked before anything is written:* the image format, the kernel size (at most 4 MiB), the UBI size against
    `data` (with room for bad blocks), and, on the way back, the TRX size against `firmware`.
- **`09_fix_crc`** (which sets the TRX length so the CFE checks only the kernel) is skipped only when `firmware` holds
  the kernel-only TRX. With a whole TRX it runs as before.

### Procedure

| Step | Image | Size limit | Settings |
|---|---|---|---|
| 1. Standard -> variant B, first upgrade | a variant B image | UBI <= 28 MiB (file <= 32 MiB) | kept |
| 2. Second upgrade | a variant B image | UBI up to ~85 MiB | kept |
| Variant B -> standard | a standard image (no marker), plain `sysupgrade` | UBI <= 28 MiB | **not** kept: `sysupgrade -b` first |

Why two upgrades: the first one is done by the old system's scripts, which only know the 32 MiB layout. They write
the variant B image the standard way. After the reboot, the new device tree shows `firmware` (with `linux` and a small
`ubi`), `board_data` and `data`. The system still runs from the small `ubi`. The second upgrade is done by the new
scripts, which see `data` and the marker and move OpenWrt to the large area.

Checks:
- Before step 1: a full flash backup, at the least of `boot`, `nvram`, `firmware` and `board_data`:
  `cat /dev/mtdN > /tmp/...`, then copied off the router.
- After step 1: `cat /proc/mtd` lists `boot`, `nvram`, `firmware`, `linux`, `ubi`, `board_data` (4 MiB) and `data`.
- Before step 2: the image must carry the marker. `platform_r7000_has_marker` from the new `platform.sh` can be run
  on it by hand. Have TFTP recovery ready.
- After step 2: `ubinfo -a` shows the UBI on `data`, `df -h /overlay` shows the large overlay, and
  `logread | grep -i ubi` has no errors.

### Ways back

Variant B never writes the CFE, nvram or the 4 MiB `board_data`, so the standard layout and stock can always come
back:
1. **A plain `sysupgrade` of a standard image** (no marker), as in the table. Settings are not kept. The UBI end mark
   in the image makes the old kernel erase the rest of the old `ubi` area at first boot.
2. **`mtd write` of a backup of `firmware`**, for exactly the state before step 1, settings included. Only from a
   system that runs from `data` (after step 2) or from failsafe, never while running from the small `ubi`. And only
   if `/sys/class/mtd/mtdN/bad_blocks` of `firmware` is 0, because `mtd write` skips bad blocks and would shift the
   dump.
3. **CFE TFTP recovery**, also when nothing boots: a standard OpenWrt R7000 `.chk` or Netgear stock firmware. The CFE
   writes only the 32 MiB firmware area.

After any of these, the variant B UBI stays in the area that the standard layout maps as read-only `board_data`. It
is ignored there, like the DD-WRT leftovers on our unit.

### The patch

[`r7000-large-image/r7000-large-image.patch`](r7000-large-image/r7000-large-image.patch), one patch for the OpenWrt
tree (`patch -p1` in the tree's top directory). It applies to OpenWrt main f2d12c92e6 and 03e16606c9 without fuzz.
On top of the [b43-next build kit](b43-next-build-kit/) the image Makefile hunk applies with fuzz 1, which is fine.
It adds or changes:
- `target/linux/bcm53xx/patches-6.18/950-ARM-dts-BCM5301X-R7000-large-image-layout.patch`: the fixed partitions above.
- `target/linux/bcm53xx/base-files/lib/upgrade/platform.sh`: the `netgear,r7000` sysupgrade path, the marker check
  and the size checks.
- `target/linux/bcm53xx/base-files/etc/uci-defaults/09_fix_crc`: the skip for the kernel-only TRX.
- `target/linux/bcm53xx/image/Makefile` and `target/linux/bcm53xx/image/r7000_layout_b`: the marker volume.

It changes nothing for other boards. A standard R7000 image built without it still installs on a variant B system,
by way back 1.

## No size check at build time

The bcm53xx image Makefile sets no `IMAGE_SIZE` for any of these devices. An image too large for the R7000's 32 MiB
is therefore only caught when it is flashed: sysupgrade writes the kernel and then the UBI part. Whether it refuses
before erasing or stops part-way, leaving the router without a working firmware, we have not tested; the CFE and
`board_data` are not touched either way, so TFTP recovery stays possible. A build-time limit for the R7000 would
catch it before that. With the large-image layout the check matters less, but the first upgrade to it and the way
back still go through the 32 MiB area.
