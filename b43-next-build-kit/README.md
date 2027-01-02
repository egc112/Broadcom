# b43-next kit: OpenWrt with b43-next for the Broadcom (bcm53xx) routers

For the **Netgear R6400 v1 and v2**, the **Netgear R6700 v1 and v3**, the **Netgear R7000**, the **Linksys EA6700** and the **Linksys EA6900 v1**
(in OpenWrt main since 2026-12-03). It builds OpenWrt main with [b43-next](https://github.com/aleferri/b43-next) as the Wi-Fi driver. b43-next
is b43 with its own copies of bcma and ssb, in one module that loads next to the kernel's. It drives the BCM4331
(HT-PHY, the 2.4 GHz radio of the R6400) and the BCM4360 (AC-PHY, both radios of the EA6900 and the R7000, and the 5 GHz
radio of the R6400).

Update of 2027-01-01: `2-B43-9a` (was `2-B43-9`), the EA6700, is now the same as its pull request
([openwrt/openwrt#28176](https://github.com/openwrt/openwrt/pull/28176)), except for the Wi-Fi driver. Switch port 5 is off
in its device tree there, so for the flow accelerator the EA6700 needs the new `3-FA-9` of the
[FA kit](../bcm53xx-performance-kit/); with both, its device tree is the same as in the `firmware-31-december` image. The other
patches are unchanged. The kit applies to OpenWrt main dc90bac4ce (2027-01-01).

Second update of 2026-12-31: `2-B43-1` pins b43-next main 3eb7ebcb (2026-12-31), which has our airtime fix itself
([#201](https://github.com/aleferri/b43-next/pull/201)), so `2-B43-7` is gone. The only other change in b43-next is access
point mode for the BCM43602 ([#211](https://github.com/aleferri/b43-next/pull/211)), a chip none of these routers has. So for
these routers the driver is the same as in the `firmware-31-december` images. The kit exactly as those images were built is
under the tag [firmware-31-december](https://github.com/egc112/Broadcom/tree/firmware-31-december/b43-next-build-kit). An
OpenWrt tree that has the earlier kit in it needs a clean `package/kernel/b43-next` first. The kit applies to OpenWrt main
835a6ef373 and 1af454c3f5 (both 2026-12-31).

Changes on 2026-12-31, the kit of the `firmware-31-december` images: `2-B43-1` pins b43-next main 06e67e52
(2026-12-30). Since the previous version that adds: on the AC-PHY, a download keeps more speed while the same station uploads
([#170](https://github.com/aleferri/b43-next/pull/170)); on the BCM4360, CCK frames are received again at 40 MHz on 2.4 GHz
when the second channel is the one below, as on channels 8-13 ([#169](https://github.com/aleferri/b43-next/pull/169)); on the
HT-PHY (BCM4331), LDPC in both directions and longer A-MSDUs ([#190](https://github.com/aleferri/b43-next/pull/190)); and a
station beside access points on one radio, on their channel ([#158](https://github.com/aleferri/b43-next/pull/158) for the
AC-PHY, [#207](https://github.com/aleferri/b43-next/pull/207) for the BCM4331). New `2-B43-7b`: received frames are passed on
without a copy, see [Receiving without a copy](#receiving-without-a-copy-rx_zerocopy). New `2-B43-7c`: mac80211 counts all the
memory its Wi-Fi queues use, see [Running out of memory](#running-out-of-memory). New `2-B43-9b`: an image for the
Netgear R6700 v1, which a user has running. The R6700 v1 and the RT-AC1900P (`2-B43-8`) now show their own names; nobody has
run those two images yet. `2-B43-6` and `2-B43-7` are refreshed (line numbers and context only). The
kit applies to OpenWrt main 835a6ef373 (Linux 6.18.71) and 1af454c3f5 (both 2026-12-31).

Changes on 2026-12-29: new `2-B43-9`, an image for the Linksys EA6700 (a user has it running); new `2-B43-8`, an image for the Netgear R6700 v3 (an R6400 v2 with another board ID and name) and the ASUS
RT-AC1900P listed on the RT-AC68U image; the `diffconfig` selects the R6700 v3. A user of each router has the image running.
The rest of the kit is unchanged and applies to OpenWrt main adf5df1988 (2026-12-29) too.

Test version, 2026-12-25: `2-B43-1` is the current #26717 (23a3070b36), which pins b43-next main 78c3cfd
(2026-12-24). Since the previous version that adds: airtime fairness, which shares the air between the stations of a
radio by time ([#167](https://github.com/aleferri/b43-next/pull/167)); on the AC-PHY, frames for a station that went
to sleep are held until it wakes up ([#78](https://github.com/aleferri/b43-next/pull/78)); and no more malformed
A-MSDUs for stations that change their power save state often
([#77](https://github.com/aleferri/b43-next/pull/77)). New `2-B43-7`, our own patch until b43-next has its own fix
([#175](https://github.com/aleferri/b43-next/issues/175)): #167 registers the airtime for every frame, which left the radio that shares its CPU with Ethernet almost nothing
when both radios download (R7000, 2.4 GHz + 5 GHz: 9 + 505 Mbit/s); the patch registers it once per interrupt
(84 + 413, before #167 87 + 409). `2-B43-4` also gives the R7000's USB LEDs their ports in the device tree.
`2-B43-6`'s package patch is refreshed (line numbers only). The kit applies to OpenWrt main e0849bb3e5 (2026-12-25,
Linux 6.18.68).

Earlier, 2026-12-23: `2-B43-1` was the #26717 of then (17b9b05590), which pinned b43-next main ed3ac374cb
(2026-12-22) itself, so the kit took #26717's pin unchanged again. Since the previous version that adds: on the
HT-PHY (BCM4331), a controller restart when the chip's PSM watchdog fires, so a wedged 2.4 GHz radio comes back by
itself ([#164](https://github.com/aleferri/b43-next/pull/164), see Known issues); the BCM4360's SPROM rev 11 antenna
gains read from the right bytes; the BCM43602 (core rev 49, SPROM rev 12) recognised
([#149](https://github.com/aleferri/b43-next/pull/149)); the PSM clock reported at start-up
([#148](https://github.com/aleferri/b43-next/pull/148)). `2-B43-6`'s package patch is refreshed (line numbers only).
The kit applied to OpenWrt main a3f65f3c81 (2026-12-23, Linux 6.18.68).

Earlier, 2026-12-20: `2-B43-1` was the current #26717 (547d29125b) with b43-next pinned at main 0d5689feb3
(2026-12-20). Since the previous version that adds: on the AC-PHY, one controller restart after an out-of-order TX
status, which revives a TX ring that would otherwise stay stuck
([#137](https://github.com/aleferri/b43-next/pull/137)); and on the N-PHY, A-MPDU members at least 4 µs apart and
HT at 40 MHz with the long guard interval ([#134](https://github.com/aleferri/b43-next/pull/134),
[#146](https://github.com/aleferri/b43-next/pull/146)). `2-B43-6`'s package patch is refreshed (line numbers only).
The kit applies to OpenWrt main f2d12c92e6 (2026-12-19, Linux 6.18.68).

Earlier, 2026-12-19: `2-B43-1` was the current #26717 (547d29125b) with b43-next pinned at main 3e9ce8f8d6
(2026-12-18), which has the fix for an AC TX status that carries the previous frame's cookie
([#135](https://github.com/aleferri/b43-next/pull/135)) and the HT-PHY fixes of
[#95](https://github.com/aleferri/b43-next/pull/95). #26717 now has the device lines itself: kmod-b43-next on the
ASUS RT-AC56U, RT-AC68U and RT-N18U, the Linksys EA6300 v1 and EA6900, the Netgear R6400 v1, v2 and v2-otp and the
R7000. So `2-B43-2` (the device lines and the wpad as a target package) and `2-B43-3` (the R7000) are gone; to use
another wpad see *wpad and per-device packages* under [Build](#build). `2-B43-6`'s package patch is refreshed
(line numbers only). The kit applies to OpenWrt main f2d12c92e6 (2026-12-19, Linux 6.18.68).

Earlier, 2026-12-16: `2-B43-1` was the #26717 of then (b5a63ae3c4) with b43-next pinned at main 8ad7231cf3
(2026-12-15), which has the fix for the TX stalls of the AC radios under load
([#124](https://github.com/aleferri/b43-next/pull/124)): the interrupt handler could lose a TX status, after which
the radio stopped sending until the driver restarted it. #26717's 808 now also sets -1 for SPROM revision 11. The R7000
has its own patch, `2-B43-3`, the commit of [openwrt/openwrt#27550](https://github.com/openwrt/openwrt/pull/27550).
The kit applies to OpenWrt main 627e6a5607 (2026-12-16).

Earlier, 2026-12-14: `2-B43-1` was the #26717 of then (ad4b653898), which pins b43-next main 2a16d656e2
(2026-12-13), so the kit no longer moves the pin itself. #26717 now has kernel patch 808, the signed 2.4 GHz RX gain
errors that the kit carried as `2-B43-7`, and a new 807 that clears only FORCEHT for the dynamic clock mode, so
`2-B43-7` is gone. New in b43-next since 44694c91f7, among others: the BAR of an AC A-MPDU whose last frame is sent
again ([#105](https://github.com/aleferri/b43-next/pull/105)), the AC-PHY's MAC suspend timeout (#110), valid VHT
MCS values after width and stream limiting (#111), front-end control 3 sub 5 (#108) and PCIe MSI interrupts in
bcma-next (#86). `2-B43-2` and `2-B43-6`'s package patch are refreshed for it (line numbers only). The kit applies
to OpenWrt main 158e6c0aec (2026-12-14).

Earlier, 2026-12-12: b43-next pinned at main 44694c91f7 (2026-12-11) instead of 54f7ed1. New in b43-next since
then, among others: the RX DMA fixes of [#97](https://github.com/aleferri/b43-next/pull/97) (the BCM4360's 2.4 GHz RX
stall), the AC-PHY channel switch (#100), the LCN and LCN40 PHYs (#94), the signed 2.4 GHz RX gain errors (#92, the
b43-next side of kernel patch 808) and the MAC address from the device tree or NVMEM (#82). `2-B43-6`'s package patch is
refreshed for it (line numbers only). The kit applies to OpenWrt main with Linux 6.18.67 (8966964a68, 2026-12-12)
unchanged.

Earlier, 2026-12-09: refreshed for OpenWrt main 3d292e894e (2026-12-09), which the kit now needs (or newer):
`2-B43-5`'s two mt76 patches are refreshed for mt76 2026-12-08 (a09ffc456d), where mt7996's 2.4 GHz set-up moved to
`mt7996_init_wiphy_band()`, and `2-B43-2` for the RT-AC68W lines; both make the same changes as before. New:
`2-B43-7`, kernel patch 807, the kernel reads the 2.4 GHz RX gain errors as signed values (in #26717 as 808 since 2026-12-14).

Earlier, 2026-12-05. Later on 2026-12-05: b43-next pinned at main 54f7ed1, with #74 merged (the HT-PHY TX
power of [#72](https://github.com/aleferri/b43-next/issues/72)) and #84 and #85 on top: #84 drops the short frames
behind the "poisoned buffer" warnings of [#83](https://github.com/aleferri/b43-next/issues/83), #85 keeps the
hardware key of re-queued HT A-MPDU frames and re-sends AC A-MPDU members; `2-B43-6`'s package patch is refreshed
for it (line numbers only). Changes earlier on 2026-12-05: `2-B43-1` is the current #26717 (aff0228fbd), which moves to
b43-next main 1027a14 and adds the two SPROM fields the LCN40-PHY needs to its kernel patch 806; the kit's pin is
#74's new head c71b6c0dd2, on that main. `2-B43-5` is the current #27148 (0db2e3a601) and the LuCI part is refreshed.
The wpad now comes from the configuration instead of each device line (see *wpad and per-device
packages* under [Build](#build)): `wpad-basic-mbedtls` is a default package of the bcm53xx target, and you can
swap it in menuconfig.
Changes on 2026-12-04: b43-next pinned at 80f18cd, the head of
[aleferri/b43-next#74](https://github.com/aleferri/b43-next/pull/74), aleferri's fix for
[#72](https://github.com/aleferri/b43-next/issues/72) (the HT-PHY's TX power: the TX power loop on every board instead of
a static gain, each rate's power offset, the TSSI settings by `pdetrange2g`). #74 is not merged yet: the pin is a
test pin, and moves to b43-next main once it is. Later on 2026-12-04: `2-B43-3-EA6900.patch` is folded into
`2-B43-2`, so the kit now needs OpenWrt main with the EA6900 board (5d7eac1ff6, 2026-12-03) or newer. Changes on 2026-12-03: b43-next pinned at e18d08b, aleferri's main
of 2026-12-03.
New: VHT (256-QAM) on 2.4 GHz, with [openwrt/openwrt#27148](https://github.com/openwrt/openwrt/pull/27148) as
`2-B43-5` and `2-B43-6`, which lets b43-next use it (see [VHT on 2.4 GHz](#vht-256-qam-on-24-ghz)). `2-B43-2` and
`2-B43-4` refreshed for main (line numbers only). Later on 2026-12-03: the EA6900 board is in OpenWrt main, so the
EA6900 board kit is gone and the `diffconfig` selects the EA6900 itself.
Changes on 2026-11-26: `2-B43-1` is the current #26717 (c3b21ea4cc), which splits
firmware 784.2 into one package per PHY type, so the R6400 lines in `2-B43-2` add `b43-firmware-784-ht` for their
BCM4331 (see [Which firmware each radio needs](#which-firmware-each-radio-needs)). #26717 now applies to OpenWrt
main as it is, so the kit's own fit-up for the brcmsmac removal is gone. New `2-B43-4`: the R7000 LEDs.
Earlier versions: the
[kit of 2026-11-25](https://github.com/egc112/Broadcom/tree/189dc0e/b43-next-build-kit), the
[kit of 2026-11-22](https://github.com/egc112/Broadcom/tree/499c3ea/b43-next-build-kit), the EA6900 kit
(b43-ac-wip, [last version](https://github.com/egc112/Broadcom/tree/d07f0a7/linksys-ea6900/build-kit)) and the
R6400 patch series in [b43-80211n](https://github.com/egc112/Broadcom/tree/3707550/b43-80211n).

## Contents

| File | What |
|---|---|
| `patches/2-B43-1-b43-next-openwrt-26717.patch` | [openwrt/openwrt#26717](https://github.com/openwrt/openwrt/pull/26717) at 23a3070b36: the `kmod-b43-next` package, with b43-next pinned at main 3eb7ebcb of 2026-12-31 (#26717 itself pins 06e67e52 of 2026-12-30 now; its later fixes to the SPROM patches are not in this version), its device lines (see [Which firmware each radio needs](#which-firmware-each-radio-needs)), and its firmware 784.2 in one package per PHY type (`b43-firmware-784-ac`, `-ht`, `-n`, `-lp`, `-g`, `-lcn`); kmod-b43 keeps `b43-firmware` (5.100.138). Its kernel patches: `806` (the BCM4352/BCM4360 family in bcma and ssb), `807` (only FORCEHT cleared for the dynamic clock mode) and `808` (the 2.4 GHz RX gain errors `rxgainerr2ga0..2` read as signed values, as Broadcom's driver does, instead of failing on `-1` or `0x420d` at boot). With [openwrt/openwrt#26255](https://github.com/openwrt/openwrt/pull/26255) at c6749e76c9, which #26717 depends on: it passes `CONFLICTS` to apk, so apk does not install kmod-b43 next to kmod-b43-next |
| `patches/2-B43-4-R7000-LEDs.patch` | the R7000 LEDs: the Internet LED (GPIO 9 white, GPIO 8 amber) with the switch LED programming that lights it, as for the R6400 (kernel patch `386-ARM-dts-BCM5301X-R7000-add-the-Internet-LED.patch`), `01_leds` triggers for the Internet, 2.4 GHz, 5 GHz and USB LEDs, which had none, and since 2026-12-25 the USB ports of the USB LEDs in the device tree (`387-ARM-dts-BCM5301X-R7000-add-the-USB-LED-trigger-sources.patch`), which ends the "Failed to get trigger sources" messages |
| `patches/2-B43-5-vht-2.4ghz-openwrt-27148.patch` | [openwrt/openwrt#27148](https://github.com/openwrt/openwrt/pull/27148) at 0db2e3a601, unchanged except for its LuCI part: VHT (256-QAM) on 2.4 GHz in mac80211 for drivers that opt in, in hostapd's configuration (`htmode` `VHT20`/`VHT40` on a 2.4 GHz radio), in iwinfo, and the opt-in for ath10k, ath10k-ct, ath11k, ath12k and mt76 (MT7615, MT7915/MT7986, MT7921, MT7925, MT7996) |
| `patches/2-B43-6-b43-next-vendor-qam256.patch` | b43-next opts in to #27148 when it is loaded with `vht2g=1` (package patch `100-vht2g-vendor-qam256.patch`); needs `2-B43-5` |
| `patches/2-B43-7b-b43-next-receive-without-a-copy.patch` | b43-next receives into buffers that it passes on as they are, instead of copying each frame (package patch `120-receive-without-a-copy.patch`, module parameter `rx_zerocopy`, on by default), see [Receiving without a copy](#receiving-without-a-copy-rx_zerocopy); goes away when b43-next has [#204](https://github.com/aleferri/b43-next/pull/204) |
| `patches/2-B43-7c-mac80211-count-amsdu-memory.patch` | mac80211 counts the memory of both frames when it joins two into an A-MSDU, so a Wi-Fi queue stays within its limit (mac80211 patch `390-mac80211-count-the-memory-of-A-MSDU-subframes.patch`), see [Running out of memory](#running-out-of-memory). It works for every driver that uses the queues of mac80211. Goes away when OpenWrt's mac80211 has wireless-next f2a11caf5efe, which builds the A-MSDUs in another place |
| `patches/2-B43-8-rt-ac1900p-and-r6700-v3.patch` | two images, each with its own name: `asus_rt-ac1900p` ([openwrt/openwrt#28087](https://github.com/openwrt/openwrt/pull/28087): the RT-AC68U's device tree with the settings for a chip of the BCM47094 family, kernel patch `330-ARM-dts-BCM5301X-add-ASUS-RT-AC1900P.patch`; nobody has run this one yet, the RT-AC68U image works on this router too) and `netgear_r6700-v3` ([#28088](https://github.com/openwrt/openwrt/pull/28088): the R6400 v2's device tree, board ID `U12H332T77_NETGEAR`, kernel patch `328-ARM-dts-BCM5301X-add-Netgear-R6700-v3.patch`); needs `2-B43-1`, goes away when both are in OpenWrt main |
| `patches/2-B43-9a-ea6700.patch` | the image `linksys_ea6700` ([openwrt/openwrt#28176](https://github.com/openwrt/openwrt/pull/28176)): device tree (kernel patch `329-ARM-dts-BCM5301X-add-Linksys-EA6700.patch`), MAC addresses, the WAN and logo LEDs, and clearing the CFE's `partialboots` counter as on the EA6900; needs `2-B43-1`, and `3-FA-9` of the [FA kit](../bcm53xx-performance-kit/) for the flow accelerator; goes away when the board is in OpenWrt main |
| `patches/2-B43-9b-r6700-v1.patch` | the image `netgear_r6700-v1` ([openwrt/openwrt#28192](https://github.com/openwrt/openwrt/pull/28192)): the R7000's device tree with its own name and the board ID `U12H270T10_NETGEAR` (kernel patch `334-ARM-dts-BCM5301X-add-Netgear-R6700-v1.patch`). A router with the test image of 2026-12-31, which shows up as an R7000, can be upgraded to it. Needs `2-B43-4` and `2-B43-8` |
| `luci/2-B43-5-luci-vht-2.4ghz-openwrt-27148.patch` | optional, #27148's LuCI part: LuCI offers "20 MHz QAM-256" and "40 MHz QAM-256" in 802.11n mode on 2.4 GHz. A patch for the LuCI feed, so it goes in after `./scripts/feeds update -a` (see Build); `apply.sh` does not apply it |
| `diffconfig` | R6400 v1 and v2, the R6700 v1 and v3, the R7000, the RT-AC1900P, the EA6700 and the EA6900 in one multi-profile build; kmod-b43-next, LuCI, iperf3, iw-full |
| `apply.sh` | applies the patches to an OpenWrt tree and adds the diffconfig to its `.config` |

## Build

Tested on OpenWrt main 60c7bca644 (2026-12-04). The R6400 itself is in OpenWrt main already. Since 2026-12-04 the
kit needs a main with the EA6900 board (5d7eac1ff6, 2026-12-03) or newer; build from main of 2026-12-12 (601457984e) or
later, which has the `nvram commit` fix (openwrt/openwrt#26981).

    git clone https://git.openwrt.org/openwrt/openwrt.git && cd openwrt
    /path/to/b43-next-build-kit/apply.sh .
    /path/to/bcm53xx-performance-kit/apply.sh .  # optional: the flow accelerator
    ./scripts/feeds update -a && ./scripts/feeds install -a
    patch -p1 -d feeds/luci < /path/to/b43-next-build-kit/luci/2-B43-5-luci-vht-2.4ghz-openwrt-27148.patch  # optional
    make defconfig && make -j$(nproc)

**By hand instead of `apply.sh`:** `patch -p1 --no-backup-if-mismatch < file` for each patch in name order, then add
the diffconfig lines to `.config`. Without that option `patch` can leave `.orig` copies in the tree; those in `base-files` end up in the image,
and the router then lists each LAN port twice after a first start.
With all kits
copied into one folder, every `*.patch` in name order gives the same tree as the three `apply.sh` runs.

**wpad and per-device packages.** #26717 gives each b43-next device `wpad-basic-mbedtls`, as OpenWrt does for
its other Wi-Fi devices. In a multi-profile build with a per-device root filesystem, selecting another wpad in
menuconfig is not enough: each image still gets `wpad-basic-mbedtls` added, next to the wpad of your choice. Swap it
per device instead, in menuconfig under Target Profile, in the device's packages field (a leading `-` removes a
package), or with lines like these in your diffconfig, one per device you build:

    CONFIG_PACKAGE_wpad-openssl=y
    CONFIG_TARGET_DEVICE_PACKAGES_bcm53xx_generic_DEVICE_netgear_r6400-v1="-wpad-basic-mbedtls wpad-openssl"
    CONFIG_TARGET_DEVICE_PACKAGES_bcm53xx_generic_DEVICE_netgear_r7000="-wpad-basic-mbedtls wpad-openssl"

Keep `CONFIG_TARGET_PER_DEVICE_ROOTFS` ("Use a per-device root filesystem that adds profile packages") on: in a
multi-profile build without it, the device packages (the Wi-Fi driver, the USB modules) do not end up in the images.

Images: `bin/targets/bcm53xx/generic/`: `*netgear_r6400-v1-squashfs.chk`, `*netgear_r6400-v2-squashfs.chk`,
`*netgear_r6700-v1-squashfs.chk`, `*netgear_r6700-v3-squashfs.chk`, `*linksys_ea6700-squashfs.trx`, `*linksys_ea6900-squashfs.trx`. b43-next runs on the kernel's own bcma bus, so the radios have the same paths in
`/etc/config/wireless` as with kmod-b43 (`.../bcma1:1`, `.../bcma2:1`).

**Upgrading from a build with b43-next's own bus** (radio paths ending in `.../bcmn0:1` and
`.../bcmn1:1`): after a sysupgrade that keeps the settings, the old radios no longer exist (`wifi-scripts: Bug: PHY
is undefined for device` in the log) and new ones appear with their Wi-Fi off, so there is no Wi-Fi at all. Point the
old radios at the new paths and remove the new ones; this keeps your SSIDs and keys (check the paths with
`wifi status` or `uci show wireless`):

    uci set wireless.radio0.path="$(uci get wireless.radio2.path)"
    uci set wireless.radio1.path="$(uci get wireless.radio3.path)"
    uci delete wireless.default_radio2; uci delete wireless.radio2
    uci delete wireless.default_radio3; uci delete wireless.radio3
    uci commit wireless; wifi

Check first that radio2 has the same band as radio0, and radio3 the same as radio1.

When openwrt#26717 is merged into OpenWrt, `2-B43-1` is no longer needed.

## VHT (256-QAM) on 2.4 GHz

Not standard 802.11n: a vendor extension (TurboQAM, NitroQAM and similar) that uses the VHT rates MCS 8 and 9 at
20 and 40 MHz on 2.4 GHz. It works only when both ends support it; others keep using HT. For b43-next it applies to the
AC-PHY (BCM4360: both radios of the R7000 and the EA6900), not to the R6400's 2.4 GHz radio (BCM4331, HT-PHY).

1. Load b43-next with `vht2g=1`: add it to the module's line in `/etc/modules.d/b43-next`, which then reads
   `b43-next fwpostfix=-784 vht2g=1`, and reboot. At runtime instead: `wifi down; rmmod b43_next; insmod b43-next
   fwpostfix=-784 vht2g=1; wifi up`.
2. Set the 2.4 GHz radio's `htmode` to `VHT20` or `VHT40` (`uci set wireless.radio0.htmode='VHT40'; uci commit
   wireless; wifi`), or in LuCI with the optional LuCI patch: mode N, width "40 MHz QAM-256". With `VHT40`, channels
   1-6 use the channel above as the second one, 7-13 the one below.
3. Check: `iw dev <interface> station dump` shows `VHT-MCS` rates for a client that supports it.

Clients: an OpenWrt router with an MT7915/MT7986 (e.g. the GL.iNet MT6000), MT7921, ath10k or ath11k radio and
#27148, or a phone or adapter with vendor 256-QAM on 2.4 GHz.

## How this kit is made, and why

- **Only b43-next.** The flow accelerator and the CPU and IRQ settings apply to every Northstar router, whatever
  its Wi-Fi driver; they are in the [FA kit](../bcm53xx-performance-kit/#how-this-kit-is-made-and-why).
- **The EA6900.** Until its board went into OpenWrt main (2026-12-03) its board support was a kit of its own,
  applied first (`1-`), and its line of the device selection a patch of its own (`2-B43-3-EA6900`): it changed a
  line that the board patch added, so `2-B43-2` could not carry it and still apply without the board. With the
  board in main that line is in `2-B43-2` since 2026-12-04. The split also ended the shared board patch of the
  earlier kits, and with it the checksum list (`.kit-applied`) of the old `apply.sh`.
- **#26717 plus #26255, without the mac80211 release bump.** #26717 depends on #26255 (open), which earlier
  versions of #26717 carried themselves; the kit adds it in front, so `2-B43-1` is the two PRs' diffs one after
  the other. #26717's `PKG_RELEASE` bump of mac80211 (now 22 to 23) is left out: a kit build does not need it, and
  each time main bumps the release itself the hunk stops applying (as on 2026-11-26, 1a638103df).
- **#26717's own b43-next.** From 2026-12-05 to 2026-12-12 the kit pinned a newer b43-next main than #26717 did.
  On 2026-12-14 #26717 pinned one as new as the kit's own pin was (2a16d656e2, 2026-12-13), and the kit took it
  unchanged. Since 2026-12-16 the kit pins main 8ad7231cf3 again, for the TX stall fix (#124), with its own
  `PKG_MIRROR_HASH`; since 2026-12-19 main 3e9ce8f8d6, for the stale-cookie fix (#135); since 2026-12-20 main
  0d5689feb3, for the AC restart after an out-of-order TX status (#137). Since 2026-12-23 #26717 pins main
  ed3ac374cb itself (with #164), and the kit takes it unchanged again; since 2026-12-25 #26717 pins 78c3cfd. Since
  2026-12-31 the kit pins its own again: first 06e67e52, which #26717 now pins too, then 3eb7ebcb, for the airtime fix (#201).
- **No device patch of its own since 2026-12-19.** #26717 has the device lines for all its boards, the R7000
  included, so the kit no longer carries them. The kit's earlier wpad change (the wpad a target default package)
  went with them: OpenWrt's own per-device packages field does the same for whoever wants another wpad.
- **The firmware by PHY type.** `kmod-b43-next` pulls in only the AC-PHY firmware. Each device line adds the
  package of every other radio type the device has, which for the boards in this kit means `-ht` on the R6400.
- **openwrt#27148 as it is.** VHT on 2.4 GHz needs mac80211, hostapd's configuration and the client's driver to
  take part, and #27148 does all of them for current OpenWrt main; the kit adds only the b43-next opt-in
  (`2-B43-6`). #27148 is an open RFC; its LuCI part is a file under `feeds/luci/` in the PR, which no build applies,
  so the kit has it as a LuCI feed patch. When #27148 changes, `2-B43-5` follows it.
- **kmod-b43-next as a module in the diffconfig (`=m`).** The devices get it as a device package. With `=y` it
  would go into every image of the build, also into those of other boards when this kit is combined with the FA
  kit, which builds all devices.

## Tested

2026-12-31, second update, b43-next main 3eb7ebcb without `2-B43-7`: compared with the source of the driver in the
`firmware-31-december` images, only the code of #211 differs. The module compiles without warnings. The
`PKG_MIRROR_HASH` is calculated from the source as OpenWrt does it. Not run on a router yet.

2026-12-31, #26717 23a3070b36 with b43-next main 06e67e52 on OpenWrt main 835a6ef373 (Linux 6.18.71): the kit applies with
the FA kit without fuzz or offsets. Built for all routers of the `firmware-31-december` release and flashed on the R7000
only. There both radios carried traffic at the same time for 21 hours and 40 minutes: no crash, no radio restart, no lost
connection, no program killed for lack of memory and all 1690 checked files intact. Every hour had a minute with a flood to a
slow client, in which at least 40 MB of low memory stayed free. Means with three-stream clients, down / up in Mbit/s:
418 / 539 on 5 GHz (80 MHz) and 82 / 193 on 2.4 GHz (40 MHz, `vht2g=1`), 504 up through NAT. A download next to four uploads
of the same client gets 46 Mbit/s on 5 GHz, with stalls in 6 of 10 runs, the longest 20 s.

2026-12-25, #26717 23a3070b36 with b43-next main 78c3cfd and `2-B43-7` on OpenWrt main e0849bb3e5 (Linux 6.18.68): the
kit applies with the other kits from one flat folder in name order, without fuzz or offsets. Built for the RT-AC68U,
EA6300 v1, EA6900, R6400 v1, v2 and v2-otp and the R7000, and flashed on the R6400 v1 and v2, the R7000 and the EA6900
(settings kept): all four come up with `kmod-b43-next` 78c3cfd7, both radios up, the interrupt layout of the FA kit's
`3-FA-8` in place and no b43-next warnings at boot. On each a client connected and carried traffic through NAT with
software + hardware offloading on, without ping loss (the EA6900 on 2.4 GHz only, the 5 GHz transmitter of our unit is
faulty). One run of 15 s each, with all routers on and sharing channels, so these are not to compare the routers;
Mbit/s, down / up:

| | 2.4 GHz | 5 GHz (80 MHz) |
|---|---|---|
| R6400 v1 | 228 / 214 (40 MHz) | 446 / 335 |
| R6400 v2 | 104 / 75 (20 MHz) | 426 / 349 |
| R7000 | 275 / 255 (40 MHz) | 669 / 451 |
| EA6900 | 161 / 129 (20 MHz) | - |

`2-B43-7` was measured on the R7000 and the R6400 v1, three driver loads per version, both radios downloading from a LAN
host (2.4 GHz + 5 GHz): R7000 87 + 409 before #167, 9 + 505 with it, 84 + 413 with the patch; R6400 v1 12 + 340, 3 + 356
and 13 + 337. Airtime fairness works the same with the patch: a fast station next to a slow one on the v1's 5 GHz radio
gets 285 Mbit/s (282 without the patch, 74 with fairness switched off).
The USB ports in `2-B43-4` came after those images and were tested in a second image on the R7000: a USB stick lights the USB 3.0 LED in the front
port and the USB 2.0 LED in the back port, and the "Failed to get trigger sources" messages are gone.

2026-12-23, #26717 17b9b05590 with b43-next main ed3ac374cb on OpenWrt main a3f65f3c81 (Linux 6.18.68): the kit
applies with the other kits from one flat folder in name order, without fuzz or offsets; `2-B43-6`'s package patch
applies to b43-next ed3ac374cb without an offset, and the `PKG_MIRROR_HASH` is reproduced from the source. Built on
OpenWrt main a3f65f3c81 (the `Firmware-23-december` release) and flashed on the R6400 v1 and v2, the R7000 and the
EA6900 (settings kept, then a power cycle): all four come up with `kmod-b43-next` ed3ac374, both radios up and the
interrupt layout of the FA kit's `3-FA-8` in place.

2026-12-20, #26717 547d29125b with b43-next main 0d5689feb3 on OpenWrt main f2d12c92e6 (Linux 6.18.68): the kit
applies with the other kits from one flat folder in name order, without fuzz or offsets; `2-B43-6`'s package patch
applies to b43-next 0d5689feb3 without an offset, and `make download` checks the kit's `PKG_MIRROR_HASH`. Built on
OpenWrt main 2d24f29baa (Linux 6.18.68) and flashed on the R7000 (settings kept): `kmod-b43-next` 0d5689fe, both
radios up (5 GHz channel 36 at 80 MHz, 2.4 GHz channel 11 at 40 MHz with `vht2g`), both carrying traffic at the
same time from one client per radio (about 245-325 Mbit/s down and 275 up on 5 GHz, 185 down and 270 up on
2.4 GHz), with no stalls and only the known `RX descriptor underrun` lines in the kernel log.

2026-12-19, #26717 547d29125b with b43-next main 3e9ce8f8d6 on OpenWrt main f2d12c92e6 (Linux 6.18.68): the kit
applies with `apply.sh` and, together with the other kits, from one flat folder in name order, without fuzz; all
692 generic and bcm53xx kernel patches apply to 6.18.68; `2-B43-6`'s package patch applies to b43-next 3e9ce8f8d6. The LuCI part is refreshed on luci 1210823 (line numbers only).
The `PKG_MIRROR_HASH` is made the way OpenWrt makes it (the same method reproduces #26717's own hash). Built
on OpenWrt main 03e16606c9 for the RT-AC68U, EA6300 v1, EA6900, R6400 v1, v2 and v2-otp and the R7000, with
`wpad-openssl` swapped in per device as described under [Build](#build): every image has `wpad-openssl` and no
`wpad-basic-mbedtls`, `kmod-b43-next` 3e9ce8f8, and `-ac` plus `-n` (EA6300 v1) or `-ht` (R6400) firmware.
Flashed on the R6400 v1 (settings kept): both radios come up (2.4 GHz channel 11, 5 GHz channel 52 at 80 MHz),
with no driver warnings in the kernel log.

2026-12-16, #26717 b5a63ae3c4 with b43-next main 8ad7231cf3 on OpenWrt main 627e6a5607 (Linux 6.18.67): the kit
applies with `apply.sh` without offsets or fuzz; `make download` checks the kit's `PKG_MIRROR_HASH`; built from the
diffconfig and flashed on the R6400 v1 and v2, R7000 and EA6900. Each comes up with `kmod-b43-next` 8ad7231c on both
radios and firmware 784.2. Short test with a GL-MT6000 client (iperf3 to the router, Mbit/s down/up): R6400 v1
134/114 (2.4 GHz HT20) and 304/361 (5 GHz VHT80); R6400 v2 134/138 and 301/366; R7000 154/182 (2.4 GHz with VHT,
three streams) and 441/494; EA6900 154/152 on 2.4 GHz (the 5 GHz radio of this unit has a hardware fault). No
b43-next or bcma warnings.

Earlier, 2026-12-14, #26717 ad4b653898 (b43-next main 2a16d656e2) on OpenWrt main 158e6c0aec (Linux 6.18.67): the kit applies
with `apply.sh` without offsets or fuzz, and together with the FA kit all kernel patches apply on 6.18.67 without
fuzz; `make download` fetches b43-next 2a16d656e2 and checks #26717's `PKG_MIRROR_HASH`; built from the diffconfig: the R6400
v1 and v2, R7000 and EA6900 images, with `kmod-b43-next` on each, `b43-firmware-784-ht` on the R6400s, and
`100-vht2g-vendor-qam256.patch` applied to the new b43-next. Not flashed yet.

2026-12-12, b43-next main 44694c91f7 on OpenWrt main 4c0619be56 (Linux 6.18.67): `PKG_MIRROR_HASH` made with
OpenWrt's git download steps, the same with the host zstd of before and after main's update to 1.6.0, and the
recipe gives the old pin's hash again; `100-vht2g-vendor-qam256.patch` refreshed (it applied with fuzz 1); the
nvram fix, b43-next and FA kits apply, and so do all their kernel patches on 6.18.67 and the mac80211 and mt76
patches on main's sources.

2026-12-05, b43-next main 54f7ed1 on the tree of the entry below: `PKG_MIRROR_HASH` made with OpenWrt's own git
download steps, and `make download` checks it against a fresh clone; `100-vht2g-vendor-qam256.patch` refreshed
(it applied with an offset of 102 lines); `kmod-b43-next` builds. The same b43-next, built the same way and loaded
at runtime (#84's three new messages raised to info level to count them): 2 hours on the R6400 v1 at 2.4 GHz HT40
(190-216 Mbit/s, no poisoned-buffer warning, 2 short frames dropped), and on the R6400 v2 both radios with two
clients (2.4 GHz HT20 126-136 Mbit/s down per client, no warnings; 5 GHz VHT80 356-426, only the known RX descriptor
underruns at full upload).

2026-12-05, OpenWrt main 60c7bca644, #26717 aff0228fbd + b43-next c71b6c0dd2, #27148 0db2e3a601: the nvram fix,
b43-next and FA kits apply with `apply.sh` without offsets or fuzz; the LuCI part applies to luci 13c437d.
`PKG_MIRROR_HASH` made with OpenWrt's own git download steps (the same steps give #26717's own hash for 1027a14).
Built from the three diffconfigs: every bcm53xx device. Every image has `wpad-basic-mbedtls` once; the R6400 images
`kmod-b43-next`, `b43-firmware-784-ht` and `-ac`, the R7000 and EA6900 images `kmod-b43-next` and `-ac`. With the two
diffconfig lines above, `make defconfig` gives `wpad-openssl=y` and `wpad-basic-mbedtls=m` (built, not in the
images). Not flashed yet.

2026-12-04, `2-B43-3` folded into `2-B43-2`, OpenWrt main 22c74e201c: the kit applies with `apply.sh` without
offsets or fuzz, and the image Makefile is byte for byte the one the two patches gave before.

2026-12-04, OpenWrt main 22c74e201c (Linux 6.18.66), b43-next 80f18cd: the nvram fix, b43-next and FA kits apply
with `apply.sh`, the kernel patches without offsets or fuzz; `PKG_MIRROR_HASH` made with OpenWrt's own git download
steps and host tools (the same steps give e18d08b's hash of 2026-12-03). Not built as images or flashed.

2026-12-03, OpenWrt main 8f4c921a7a, b43-next e18d08b, #27148 b9f9f853b3: the four kits apply with `apply.sh`
(nvram, EA6900 board, b43-next, FA) and from one flat folder in name order, without offsets or fuzz; the LuCI
patch applies to luci a04e078. Built: R6400 v1 and v2, R7000 and EA6900 with `kmod-b43-next`, plus `kmod-mt7915e`
to compile #27148's mt76 part (MT7915/MT7986); mac80211, mt76 and b43-next built with the patches in. Not flashed
yet; VHT on 2.4 GHz with this kit not yet tested on hardware.
2026-11-23, OpenWrt main f8145e6545: the three kits apply in every combination (each alone, any two, all three
in order) and from one flat folder in name order; the kernel patches apply with and without the EA6900 board kit.
All three kits built together from their diffconfigs alone: all 40 bcm53xx devices, the R6400 v1, v2 and v2-otp
and the EA6900 with `kmod-b43-next` and `wpad-openssl`, every other device with OpenWrt's own Wi-Fi packages.
Not flashed yet with these exact files.
2026-11-28, OpenWrt main 10658eef27: `2-B43-1` with b43-next aef7dde applies and builds; the mirror hash is that
of the downloaded tarball. On the R6400 v1 b43-next detects both radios (4331 and 4360); they came up after the
radio path fix above (not yet checked for warnings over a longer run).
2026-11-25, OpenWrt main 64c777f3af: the R7000 added and the devices on OpenWrt's default wpad; the three kits
apply, and `make defconfig` gives the R6400 v1, the R7000 and the EA6900 `wpad-basic-mbedtls kmod-b43-next`.
2026-11-26, OpenWrt main f76496253d (#26717 c3b21ea4cc, #26255 c6749e76c9): the three kits apply in every
combination and from one flat folder in name order. All three kits built together (all 40 bcm53xx devices): the
R6400 v1, v2 and v2-otp images have `b43-next.ko` with the AC- and HT-PHY firmware in `/lib/firmware/b43-784`, the
R7000 and EA6900 images `b43-next.ko` with the AC-PHY files only; no image has both `b43.ko` and `b43-next.ko`. Not
flashed yet with these exact files. The same day on main 15df7fcd24, after main's own mac80211 release bump:
`2-B43-1` without #26717's bump applies with the other kits, and the package scan defines all six
`b43-firmware-784` packages.
2026-11-26, R7000 flashed with the kit (main 15df7fcd24, b43-next 8563e370): both BCM4360 radios up and beaconing
(2.4 GHz HT20, 5 GHz VHT80); no client test yet. Internet LED dark: the bootloader leaves switch LED function 1 at
0x0324 with no port mapped. Writing `2-B43-4`'s values at runtime lit it white (GPIO 9 low) and amber (GPIO 8 low)
with WAN link; netdev triggers lit the 2.4 and 5 GHz LEDs. Its kernel patch applies with and without the flow
accelerator kit. Built and flashed the same day: the Internet LED lights white with WAN link and goes dark without,
the 2.4 GHz and 5 GHz LEDs light white, a USB stick in
the front port lights USB LED 1 and in the back port USB LED 2. After a sysupgrade with kept settings,
`/etc/config/system` has no LED sections, so the LEDs stay dark until they are added (a fresh install adds them).
Wi-Fi the same day, MT6000 as client, iperf3 to a wired PC: 5 GHz VHT80 3 streams up 497-509, down 408-414 Mbit/s;
2.4 GHz HT20 up 120-130, down 127-132 Mbit/s. On 2.4 GHz only after `nvram set pci/1/1/txchain=7`,
`pci/1/1/rxchain=7`, `nvram commit`: this R7000's NVRAM has no chain masks for the 2.4 GHz card (the 5 GHz card
has 7), b43-next then uses 2 chains (MCS 0-15, 85-95 Mbit/s); DD-WRT sets the same 7 for the R7000. This R7000
came to OpenWrt from Netgear's firmware after a DD-WRT reset, so this is likely the stock NVRAM; a router flashed
straight from DD-WRT probably still has DD-WRT's values. After any `nvram commit`, check the partition before you
reboot: [the NVRAM warning](../README.md#warning-nvram-commit-can-leave-the-router-without-ethernet).

Radios, 2026-11-21 (main 6bd48701ef, b43-next 625d906, the same b43-next and device selection):

- **R6400 v2**: BCM4331 and BCM4360 up, 4 SSIDs at 2.4 GHz and VHT80 at 5 GHz, no warnings.
- **EA6900**: both BCM4360 radios up (2.4 GHz HT20, 5 GHz VHT80), no warnings. On 2026-11-23 also with
  #26789 v3 under it.
- **R6400 v1**: both radios up.

Earlier versions (pin 51b501e and 89dd44f, 2026-11-17/19): BCM4331 at 2.4 GHz, 4 SSIDs, DL-WRX36 client, TCP to a
wired LAN host: HT20 about 150 up / 105 down, HT40 about 325 up / 210 down Mbit/s, MCS 23 (three streams); a
2-hour soak with clients on both bands without stalls or errors; the 5 GHz radio (BCM4360, VHT80) about 360 down
/ 380 up Mbit/s. EA6900, MT6000 client, iperf3 to the router itself: 2.4 GHz 139-143 Mbit/s both ways, 5 GHz VHT80
372 down / 204-210 up Mbit/s.

## Which firmware each radio needs

b43-next loads firmware 784.2 from `/lib/firmware/b43-784`. #26717 splits it into one package per PHY type, from
the file list of `b43-fwsquash.py`; `kmod-b43-next` pulls in `b43-firmware-784-ac`, any other type has to be on the
device's `DEVICE_PACKAGES` line. The PHY type and core revision of a radio are in its boot log, e.g.
`b43-phy0: Broadcom 43217 WLAN found (core revision 30)` and `Found PHY: Analog 9, Type 4 (N), Revision 17`.

| Package | PHY (boot log `Type`) | Core revisions | Radios | Boards with b43-next |
|---|---|---|---|---|
| `b43-firmware-784-ac`, comes with `kmod-b43-next` | AC (11) | 40, 42 | BCM4352, BCM4360 (42) | R6400 v1/v2 5 GHz, R7000 and EA6900 both radios; ASUS RT-AC56U 5 GHz, RT-AC68U / RT-AC66U B1 both radios (#26718, #26719) |
| `b43-firmware-784-ht` | HT (7) | 26, 29 | BCM4331 (29) | R6400 v1/v2 2.4 GHz |
| `b43-firmware-784-n` | N (4) | 11-12, 16-19, 22-23, 25, 28, 30 | BCM43217 (30), BCM43227 | ASUS RT-AC56U 2.4 GHz (#26718) |
| `b43-firmware-784-lp` | LP (5) | 13-15 | | |
| `b43-firmware-784-g` | A (0), G (2) | 5-10, 13 (13 also needs `ucode13.fw` from `-lp`) | | |
| `b43-firmware-784-lcn` | LCN (8), LCN40 (10) | 24, 25, 28; 33 | | |

The core revisions are those of the microcode files in each package (the 2026-11-26 build). 784.2 has no
microcode for core revisions 2-4, so those cores are not covered. For the boards in this kit: the R6400 v1, v2 and
v2-otp get `-ht` on their line in #26717 (`B43_NEXT_HT`), the RT-AC56U and the EA6300 v1 `-n` (`B43_NEXT_N`); the R7000 and the EA6900 need nothing extra. A board on kmod-b43
keeps `b43-firmware` (5.100.138, in `/lib/firmware/b43`) and is not affected.

## Testing the Wi-Fi throughput

Measure only the Wi-Fi: run [iperf3](https://iperf.fr/iperf-download.php) between a client on Wi-Fi (laptop, phone)
and another PC wired to the router's LAN, not to the router itself. iperf3 on the router uses the router's own CPU for
the test traffic, which then competes with the Wi-Fi driver. On the wired PC run `iperf3 -s`; on the Wi-Fi client:

```
iperf3 -c <wired PC> -t 30        # upload: client -> router -> PC
iperf3 -c <wired PC> -t 30 -R     # download: PC -> router -> client
```

Test each direction on its own (not `--bidir`), with 30 s runs, and check on the client that it really uses the Wi-Fi
(not a wired link or another network).

**Expect a large spread.** Wi-Fi throughput varies a lot from run to run and from day to day: with the distance and
walls between client and router, the client's orientation, other networks and devices on the same or overlapping
channels (also your own), interference (microwaves, Bluetooth, USB 3), the channel width the client gets, and on
DFS channels radar checks. Repeat each test several times and compare averages, change one thing at a time, and
compare drivers or settings only under the same conditions, ideally the same day and in the same place.

**What to expect: the download is slower than the upload.** With b43-next the router sending to the client (download)
is usually clearly slower than the client sending to the router (upload). Our R7000 at 5 GHz VHT80 with a 3-stream
client: about 410 Mbit/s down against about 505 up. This is normal for this driver and not a fault of your router:
- **Upload:** the client's Wi-Fi chip and firmware build the aggregates (A-MPDUs) and do the hard work; the router
  only receives them and answers with a block ack, which its hardware does.
- **Download:** b43-next hands every frame to the radio from the router's CPU (a 1 GHz dual-core ARM), and each
  transmit status comes back through the driver. That is much more CPU work per frame, and the aggregates come out
  smaller than a modern client's firmware makes them.
- **No TX beamforming:** b43-next does not beamform its transmissions, while a modern client may beamform its upload
  to the router.
- **Retransmissions and rate control:** frames the client misses are sent again, and the rate the router picks for
  the client costs or gains the most on the download. iperf3's `Retr` column shows the retransmissions.
- **Receiver overload:** with the client a few centimetres from the router (signal stronger than about -30 dBm) the
  receivers are overloaded, which by itself costs rate and gives retransmissions. Test with a metre or two between
  them (as @flatstik notes in [aleferri/b43-next#122](https://github.com/aleferri/b43-next/issues/122#issuecomment-7725420224)).
- **5 GHz TX power and the primary channel:** b43-next picks the 5 GHz TX power limits by the primary channel, also
  in an 80 MHz channel ([aleferri/b43-next#90](https://github.com/aleferri/b43-next/issues/90)); with primary 36 we
  measured the router about 7 dB weaker than with primary 40 in the same 36-48 block. If the download is low on 36,
  try 40 or 44.

For more throughput on the router's side (RPS for the Wi-Fi interfaces, a fixed interrupt layout, GRO), see the
[performance kit](../bcm53xx-performance-kit/README.md).

## Debug output and a debug build

**Log level (any build).** The module parameter `verbose` sets what b43-next logs: `0` errors, `1` + warnings,
`2` + info (the default), `3` + debug messages. Change it on the router without a reload:

```
echo 3 > /sys/module/b43_next/parameters/verbose     # debug messages on
echo 2 > /sys/module/b43_next/parameters/verbose     # back to the default
```

or for good: add `verbose=3` to the b43-next line in `/etc/modules.d/` (e.g. `b43-next verbose=3`) and reboot.
The messages show in `logread` as `b43-phyN debug: ...`. Level 3 makes the log busier; use it to catch a problem,
for example: set it, wait for the next stall, then send the `logread` output with your report.

**Debug build.** Two build options add more, for testing only (not for an image you hand to others):

- `B43_NEXT_DEBUG=y`:
  - makes `verbose=3` the default;
  - adds the AC-PHY bring-up markers (`AC-PHY: <function>: <step>`), which a normal build leaves out;
  - adds debugfs under `/sys/kernel/debug/b43_next/phyN/`:
    - `txstat`: the recent TX statuses;
    - `restart`: forces a controller restart;
    - `debug_*` switches for more output (DMA, firmware, keys, TX power, statistics);
    - `mmio*`/`shm*` read and write files that give root direct access to the chip's registers and shared memory;
  - adds per-ring DMA statistics and stricter internal checks (a wrong PHY pointer then crashes at once instead of
    corrupting something quietly).
- `B43_NEXT_CALSTAT=y` (needs `B43_NEXT_DEBUG=y`): the calibration statistics, what each calibration measured,
  decided and computed. Under `/sys/kernel/debug/b43_next/phyN/cal/`:
  - `echo 1 > cal/enable` clears earlier statistics and starts recording;
  - `cal/all` lists every entry in the order it was recorded, `cal/<calibration>/<entry>` holds the latest value
    or a ring of the last ones;
  - copy the results before `echo 0 > cal/enable`, which stops recording and frees the data.

  The details are in b43-next's
  [Hitchhiker's guide](https://github.com/aleferri/b43-next/blob/main/docs/hitchhikers-guide.md#the-calibration-statistics).

The OpenWrt package has no menu option for them yet. After applying the kit, add them to the package's make flags,
then build the module again (or the whole image):

```
sed -i 's/^PKG_MAKE_FLAGS := CONFIG_MAC80211=m/& B43_NEXT_DEBUG=y B43_NEXT_CALSTAT=y/' package/kernel/b43-next/Makefile
make package/kernel/b43-next/{clean,compile} V=s
```

debugfs needs `CONFIG_KERNEL_DEBUG_FS=y`, OpenWrt's default. Install the new `kmod-b43-next` package from
`bin/targets/bcm53xx/generic/packages/` (or flash the new image); the module must come from the same build tree as
the image on the router. Outside OpenWrt the same options are plain make variables:
`make B43_NEXT_DEBUG=y B43_NEXT_CALSTAT=y`.

## Log messages: what is normal

A boot log (`dmesg`, `logread`) of these routers holds a number of warnings and "failed" lines that look worrying
but are normal. They show on the R6400 v1, the R7000 and the EA6900 alike (OpenWrt main, 6.18 kernel), and on
stock OpenWrt without b43-next as well, unless noted.

**At boot, all three routers:**

| Message | What it means |
|---|---|
| `CPU: WARNING: CPU(s) started in wrong/inconsistent modes (primary CPU mode 0x13)` | The bootloader (CFE) starts the CPUs that way; harmless on every Northstar router |
| `bcma-host-soc 18000000.axi: bus0: bcma_of_get_irq() failed with rc=-22` (8 or 9 times) | Cores of the chip that have no interrupt in the device tree; nothing uses them |
| `bgmac_bcma bcma0:N: Support for Roboswitch not implemented` | The Ethernet driver leaves the switch to its own driver (b53), as it should |
| `bgmac_bcma bcma0:6: Unsupported core_unit 3` and `probe with driver bgmac_bcma failed with error -524` | The chip's fourth Ethernet core, which these routers don't use |
| `pci 000N:00:00.0: bridge configuration invalid ([bus 00-00]), reconfiguring` | The kernel sets up the PCIe bridges itself; normal |
| `bcma-pci-bridge …: Invalid SPROM read from the PCIe card, trying to use fallback SPROM` | The radios have no SPROM of their own; their calibration comes from the router's NVRAM (the "fallback SPROM"), as intended |
| `Failed to create device link (0x180) with supplier regulator-usb… for /axi@18000000/usb…` | A device tree detail; USB works |
| `gpio gpiochip0: Static allocation of GPIO base is deprecated, use dynamic allocation.` | A notice for driver developers |
| `check access for rdinit=/init failed: -2, ignoring` | Normal for OpenWrt, which has no initramfs here |
| `mtdblock: MTD device 'nvram' is NAND, please consider using UBI block devices instead.` | A notice; OpenWrt reads the NVRAM this way on purpose |

**On one router only:**

| Router | Message | What it means |
|---|---|---|
| EA6900 | `bgmac_bcma bcma0:4: Invalid MAC addr: 00:00:00:00:00:00` and `Using random MAC: …` | The NVRAM has no address for the second Ethernet port (`et1macaddr`); that port (eth1) is not used and stays down, so a random address is fine. The LAN, WAN and Wi-Fi addresses are the router's own |
| R7000 | `leds bcm53xx:white:usb3: Failed to get trigger sources for /leds/led-usb3` (a few times) | Images from before 2026-12-25 only: the USB LEDs' device tree entries lacked their ports; the LEDs work. The kit's `2-B43-4` adds them since, as [openwrt/openwrt#26631](https://github.com/openwrt/openwrt/pull/26631) did for the R6400 |

**From b43-next, at every load or `wifi` reload (log level 2, the default):** `Broadcom NNNN WLAN found`,
`Found PHY: …`, `Found Radio: …`, `Loading firmware version 784.2 …`, a block of about ten `beaconing: …` lines
per radio (a summary of the beacon set-up), `phy-ac: set_channel chN … start`, and the interfaces' `entered
promiscuous mode` / `entered allmulticast mode`.

**From b43-next while it runs, harmless:**

- `RX descriptor underrun`: under a heavy upload the receive ring was full for a moment; the driver empties it
  again and the throughput is not affected (see Known issues).
- `PHY transmission error; first TX fault saved by the ucode: …` on the 5 GHz radio now and then, followed by a
  block of `TX fault: …` lines laid out like the `beaconing: …` block: information about that one fault (see Known
  issues).
- `TX status on DMA ring N with the cookie of the last one (…): taken for slot …` (b43-next from 2026-12-18 on): a
  few times a day on the BCM4360; the driver recognised a known firmware quirk and handled it.

**Worth a report** (with the `logread` output around it):  
- `Out of order TX status report on DMA ring …`  
- `Controller RESET` or `Controller restarted` line (from 2026-12-20 on the AC-PHY an out-of-order status is followed
by one restart that brings the TX ring back in about half a second; still rare, so still worth a report), `PSM watchdog`  
- `MAC suspend failed` (repeating about once a second it means the radio has wedged, see Known issues)   
- `WARNING:` or `BUG:` with a call trace, or Wi-Fi that stops passing traffic.  

## Receiving without a copy (`rx_zerocopy`)

**In short:** since 2026-12-31 the b43-next kit passes received Wi-Fi frames up without copying them. Uploads through the
router get about 25 % faster. It is on by default, and for a normal router there is no reason to change it. Is the router
mainly a NAS or server for Wi-Fi clients, then make the TCP buffer larger or switch it off.

Measured on the R6400 v1 (2026-12-30, 5 GHz, one client with three streams at MCS 9), Mbit/s:

| | without | with | with, larger TCP buffer |
|---|---|---|---|
| Upload through the router (NAT) | 388 | **485** | 478 |
| Upload to a LAN host | 397 | **485** | |
| Download from a LAN host | 365 | 359 | |
| Both radios uploading (5 + 2.4 GHz) | 358 + 81 | **360 + 152** | |
| Upload to the router itself | **326** | 297 | 315 |
| Upload to the router itself, MTU 2280 | **397** | 274 | |

**Why an upload to the router itself gets slower.** TCP sizes its receive window by the memory the packets take. Without
the copy a packet keeps the whole 2 KB buffer it came in, so the same amount of memory holds less data, and the sender has to
wait more often. Traffic through the router does not end in a TCP buffer of the router, so it has no such limit.

### A larger TCP buffer

Only for uploads that end on the router itself (a NAS, a file server, a backup target); it does nothing for traffic through the
router. OpenWrt picks the largest TCP receive buffer by the amount of memory: 914176 bytes on the R6400 v1 with 256 MB.
Doubling it brought back most of the loss, from 297 to 315 Mbit/s. To try it until the next reboot:

```sh
sysctl -w net.ipv4.tcp_rmem="4096 131072 1828352"
```

To keep it:

```sh
echo 'net.ipv4.tcp_rmem=4096 131072 1828352' >> /etc/sysctl.conf
```

Each connection to the router can then use more memory, so do not make it much larger on a router with 256 MB. To undo it,
remove the line and reboot.

### Switching it off

That can help when
- **the router is mainly a NAS or server that clients write to over Wi-Fi,** and the larger TCP buffer is not enough. We
  measured with iperf3, not with a real file server, so let us know what you find;
- **you use an MTU above 1500 on the Wi-Fi link.** Such a frame takes two buffers and is copied after all. Phones, laptops,
  the internet and a normal LAN use 1500 at most, so this is rare;
- **you are looking for the cause of a Wi-Fi problem** and want to rule this part out.

```sh
grep -q rx_zerocopy /etc/modules.d/b43-next || sed -i 's/^b43-next.*/& rx_zerocopy=0/' /etc/modules.d/b43-next
reboot
```

`cat /sys/module/b43_next/parameters/rx_zerocopy` then gives `0`. A sysupgrade puts the file back as the image has it, so
make the change again after one. To switch it on again, remove ` rx_zerocopy=0` from the line and reboot.

## Running out of memory

**In short:** you will probably never need this. But if programs on the router get killed while a slow Wi-Fi client is being
sent a lot of data, use a build from 2026-12-31 or later, and if it still happens set a lower limit for the Wi-Fi queues: `txq_memory_limit`. On the R7000, 4 MB cost no speed on 5 GHz and
at most a few percent on 2.4 GHz.

**How to recognise it.** The log has lines such as:

```
procd invoked oom-killer: gfp_mask=0x140cc0(GFP_USER|__GFP_COMP), order=0, oom_score_adj=0
Out of memory: Killed process 1684 (hostapd) ...
```

The count since boot is in `grep oom_kill /proc/vmstat`; 0 is good. Often it is `dnsmasq` that is killed. OpenWrt starts it
again by itself, so all you may notice is that names don't resolve for a few seconds.

**Why it happens.** Packets for a Wi-Fi client wait in a queue in the router. When much more comes in than a slow client can
receive, that queue grows. It has a limit, 16 MB per radio with VHT and 4 MB for a radio without. But the Wi-Fi code of
Linux (mac80211) puts two packets together (A-MSDU) and counts the memory of only the first one, so the queue can take a lot
more than its limit. Since 2026-12-31 the kit has a patch that counts both (`2-B43-7c`). On a router with 256 MB, the kernel and the network can use only half of that memory, so there it runs
out first.

We saw it on the R7000 in a stress test made for this: a client at a low rate, flooded with 60 Mbit/s while 5 GHz uploads at
full speed. In 18 hours of tests without that patch, with 36 such minutes, four programs were killed. Ordinary downloads and streams slow
down by themselves when a client cannot keep up, and in normal use we have not seen the problem.

### The setting

To try it, without interrupting Wi-Fi, until Wi-Fi or the router restarts (4194304 = 4 MB):

```sh
iw phy phy0 set txq memory_limit 4194304
iw phy phy1 set txq memory_limit 4194304
iw phy phy0 get txq        # shows the limit
```

To keep it:

```sh
uci set wireless.radio0.txq_memory_limit='4194304'
uci set wireless.radio1.txq_memory_limit='4194304'
uci commit wireless
wifi reload
```

This works in OpenWrt main with any Wi-Fi driver that uses the queues of mac80211. To undo it, delete the two options
(`uci delete wireless.radio0.txq_memory_limit`) and do `uci commit wireless` and `wifi reload`.

The limit is per radio, so you can also lower it for one radio only. 2.4 GHz matters most, as its clients are the slowest.
Which radio is which: `uci get wireless.radio0.band`.

### What it costs

Measured on the R7000 (2026-12-31, with `vht2g=1` and [receiving without a copy](#receiving-without-a-copy-rx_zerocopy), but
without the patch `2-B43-7c`), means of two runs, speeds in Mbit/s:

| | 16 MB (default) | 8 MB | 4 MB |
|---|---|---|---|
| 5 GHz download, one connection | 516 | 516 | 516 |
| 5 GHz download, eight connections | 496 | 499 | 498 |
| 2.4 GHz download | 175 | 168 | 169 |
| Stress test, slow 2.4 GHz client: lowest free memory (`LowFree`) | 15 MB | 45 MB | 60 MB |
| Stress test, slow 5 GHz client: lowest free memory (`LowFree`) | 54 MB | | 72 MB |

With `2-B43-7c` the default of 16 MB left 41-45 MB free in the same test with the slow 2.4 GHz client and 62-64 MB with the slow
5 GHz client, at the same speeds, and no program was killed. So with this kit you normally need no lower limit.

The 3-4 % on 2.4 GHz is within what the link varied by itself. We did not test clients faster than about 520 Mbit/s; a very
fast client could need more than 4 MB. Then use 8 MB (8388608).

With `rx_zerocopy=0` memory gets tighter: in the same stress test one run at 16 MB had 23 programs killed and a later one
none, and with `2-B43-7c` one was killed. At 4 MB none were killed, so set that limit if you switch `rx_zerocopy` off.

### Does a smaller ad blocker list help?

No. On the R7000, adblock with 350,000 domains takes about 33 MB, but programs and `/tmp` use the other half of the memory.
In the stress test `LowFree` was just as low without it (15-16 MB both ways). `dnsmasq` is often the program that gets
killed, because with such a list it is the largest one.

## Known issues

- **An encrypted 2.4 GHz mesh (802.11s) on a BCM4360, seen on the R7000: the radio can restart while TCP runs over the
  mesh. To link two routers, use WDS instead.** The kernel log shows `PHY transmission error`, `PSM microcode watchdog
  fired` and `Controller RESET`. The radio comes back by itself, but TCP gets slow. In our tests (channel 11, HT40, to
  an R6400 v1 behind one brick wall) most rounds of one minute had between 1 and 29 restarts. An open mesh does not
  have this, nor does a normal access point. Reported as [b43-next#223](https://github.com/aleferri/b43-next/issues/223).
  - **WDS** (`option wds '1'` on the access point and on the station) had no restarts and was faster. Tested with an
    R6400 v1 (six rounds, TCP 156-224 Mbit/s) and with a GL-MT6000, a MediaTek router (four rounds, TCP 229-249 Mbit/s,
    with each of the two as the access point). The radio can still serve normal clients, which it cannot next to a mesh.
    If WDS works between your routers, it is the better choice. But it is not a standard, so it does not work between
    all chipsets and firmwares.
  - **If WDS does not work**, use the mesh, which is a standard, and load `b43-next` with `nohwcrypt=1` (in
    `/etc/modules.d/b43-next`). That also had no restarts, but the mesh then runs at 60 to 70 Mbit/s, and both radios of
    the router encrypt in software.
  - A mesh on 5 GHz and a mesh on the EA6700, EA6900 or R6700 are not tested for this.
- With `legacy_rates` off (the OpenWrt default) the AP beacons at 6 Mb/s and does not answer probe
  requests sent at CCK rates; some scanners then show the AP coming and going. `option legacy_rates '1'`
  on the radio changes that.
- Some simple 2.4 GHz devices (IoT plugs, sensors and the like) have trouble with LDPC, the stronger error correction
  of 802.11n, although they say they support it: they connect badly, drop out or are slow. LDPC is on by default; to
  switch it off for the 2.4 GHz radio (`radio0` here, check yours with `uci show wireless | grep band`):

  ```sh
  uci set wireless.radio0.ldpc='0'
  uci commit wireless
  wifi reload
  ```

  This works in both directions, for all clients of that radio; `uci delete wireless.radio0.ldpc` and the last two
  lines switch it on again. Measured on the 2.4 GHz radio of the R6400 v1 (BCM4331) and the R7000 (BCM4360): no frame
  with LDPC either way with the option at 0, all of them with it on. The EA6900 has the same BCM4360, not measured
  there. LDPC helps at a weak signal, so leave it on if nothing is wrong. The BCM4331 itself sends LDPC only from
  [b43-next#190](https://github.com/aleferri/b43-next/pull/190) on (in this kit since 2026-12-31); it already received it.
- "PHY transmission error": on the 5 GHz radio (BCM4360) now and then one warning at a `wifi` reload, harmless (the
  AC-PHY only logs it). On the 2.4 GHz radio (BCM4331) each error counts towards a controller restart after 1000,
  so report it if it does show up.
- The 2.4 GHz radio (BCM4331) can wedge under hours of continuous full load (4 times in about 24 hours of alternating
  upload and download runs on the R6400 v1): `MAC suspend failed` then repeats about once a second, the radio's
  stations are dropped and it stays silent until `wifi down; wifi up` (or a reboot). Since the 2026-12-23 version
  (b43-next ed3ac374cb, [#164](https://github.com/aleferri/b43-next/pull/164)) the chip's own watchdog triggers a
  controller restart, as on the AC-PHY: the kernel log shows `PSM microcode watchdog fired` and the radio comes back
  by itself (in tests the station lost under 1 second of traffic). Please report it if the radio does not come back.
- The R6400's 5 GHz radio (BCM4360) at full upload speed: "RX descriptor underrun" warnings (34 in 2 hours); the
  RX ring was full and the driver empties it again, throughput unaffected. The EA6900 shows the same. RPS for the
  Wi-Fi interfaces (in the FA kit) avoids them in our runs.

## Sources

| Part | Author | Based on |
|---|---|---|
| `2-B43-1` | Ville Takio (flatstik); kernel patch 808 by Erik Conijn; #26255 by Josef Schlehofer (BKPepe) | openwrt/openwrt#26717 and #26255; #26717's mac80211 release bump left out (Erik Conijn) |
| b43-next itself | Alessio Ferri and contributors | downloaded at build time; its sources are documented in its own repository |
| `diffconfig`, `apply.sh` | Erik Conijn | OpenWrt's own image Makefile and package configuration |
| `2-B43-4` | Erik Conijn | the R6400 switch LED patch in OpenWrt (319); the Internet LED GPIO from DD-WRT's `ledconfig.c` |
| `2-B43-5` and its LuCI part | Shine- (openwrt/openwrt#27148); the mac80211, iwinfo and ath patches by Christian Marangi (Ansuel), from openwrt/openwrt#12904; the mt76 opt-in by DENG Qingfang and rany | openwrt/openwrt#27148 at 0db2e3a601 |
| `2-B43-6` | Erik Conijn | b43-next's `vht2g` parameter (aleferri/b43-next#65) |
| `2-B43-7b` | Erik Conijn | aleferri/b43-next#204, for aleferri/b43-next#144 |
| `2-B43-7c` | Erik Conijn | mac80211's `ieee80211_amsdu_aggregate()`; the check for a socket as in the kernel's `pskb_expand_head()` |
| `2-B43-9b` | Erik Conijn | OpenWrt's R7000 device; the board ID from Netgear's own R6700 v1 firmware file |

The b43 firmware (from Broadcom's driver 6.30.163.46) is downloaded at build time, as for OpenWrt's kmod-b43;
the kit contains no firmware or Broadcom-derived code.
