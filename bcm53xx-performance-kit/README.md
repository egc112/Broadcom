# FA kit: the flow accelerator for the Northstar routers (bcm53xx)

For OpenWrt main on the Broadcom Northstar routers (target bcm53xx: BCM4708, BCM4709, BCM47081, BCM47094). It
builds in the hardware flow accelerator (FA) as the hardware path of OpenWrt's flow offloading, as in
[openwrt/openwrt#26789](https://github.com/openwrt/openwrt/pull/26789), on all boards where it can work, with
irqbalance, a fixed layout for the Ethernet and Wi-Fi interrupts and RPS for the Wi-Fi interfaces. It holds no Wi-Fi driver: for b43-next on the R6400 and the EA6900,
use the [b43-next kit](../b43-next-build-kit/) as well. The EA6900 is in OpenWrt
main since 2026-12-03.

> **To switch the FA on:** turn on software **and** hardware flow offloading (LuCI, Network > Firewall, Routing/NAT
> Offloading), save, and **reboot**. Turning it off also takes a reboot to take the FA out of the path; until then
> the flows just run in software. Without the reboot the FA is not used, even with both options on: conntrack then
> shows `[OFFLOAD]`, not `[HW_OFFLOAD]`. After a sysupgrade that keeps the settings, the FA is on from the first
> boot. Why a reboot: see [The tag is switched at boot](#how-this-kit-is-made-and-why).

Test version, 2026-11-23. Until 2026-11-22 this kit was called the bcm53xx performance kit
([last version](https://github.com/egc112/Broadcom/tree/499c3ea/bcm53xx-performance-kit)); the directory keeps that
name, so links to it keep working. Changes: #26789 v3
(strrs's bridge-address checks in 703, the WAN MAC from nvram for the RT-N18U, R6400 and EA6900); the EA6900 board
and the EA6900 parts of #26789 moved out (`1-EA6900-1` in the board kit, `3-FA-6-EA6900` here); the old `Perf-2`
(#25131) and `Perf-3` (packet steering) are part of #26789 now. Later on 2026-11-23: strrs's preinit hook switches
the FA's tag on only with hardware flow offloading, so the kit's own 734 is gone, and #26789 no longer names the
tag in any device tree (EA6900: 328 dropped, 329 without its tag line; RT-N18U: 384).
2026-12-03: with the EA6900 in OpenWrt main, `3-FA-6-EA6900` is folded back into `3-FA-1`, which is #26789 again
with its EA6900 parts.
2026-12-04: OpenWrt main moved to Linux 6.18.66, which has Florian Fainelli's 2 Gbit/s fixes (080/081): they are gone
from `3-FA-1`, as from #26789, and the kit's kernel patches are refreshed for 6.18.66. The kit now needs main with
6.18.66 (2026-12-03 22:52, b37e338a57) or later.
2026-12-12: OpenWrt main moved to Linux 6.18.67 (8966964a68), and `3-FA-1` (#26789 at 7091df4269) no longer
applied. `3-FA-1` is now that PR rebased onto 8966964a68 (#26789 at 896e5157b4), every commit refreshed, with one change in content: 6.18.67
takes the destination address after a prepended tag for the link-local check in tag_brcm's `brcm_tag_rcv_ll()`,
and 725 adds its CPU port condition to that check. On 6.18.67 the old 725 would have applied, with fuzz, to the same
line in another function. 760 (PPPoE) is part of #26789 now, so `3-FA-3` is gone, and the RT-N18U's 384 is folded
into its 379, as in the PR. `3-FA-2` is refreshed (line numbers only). The kit needs main with 6.18.67 or later.
2027-01-01: new `3-FA-9`, port 5 for the Linksys EA6700, whose device tree in the b43-next kit is now that of
openwrt/openwrt#28176. The result is the device tree of the `firmware-31-december` image. We have not measured the FA on
this router.

## Before you flash: a risk of bricking

This kit changes how the CPU talks to the switch on 32 boards: port 8 becomes the CPU port and port 5 a second
one. It was tested on three of them: the **R6400 v1**, the **R6400 v2** and the **EA6900**. On every other board
it is only compile-tested. If the switch does not come up on such a board, **all wired ports are dead**, and
OpenWrt's failsafe mode does not help, because failsafe uses the same switch.

The FA's own tag is less of a risk: the switch always boots with the regular tag, and only a normal boot with
hardware flow offloading on switches it (see [below](#flow-accelerator)). Failsafe never does, so if the network
fails only with hardware offloading on, failsafe gets you in to turn it off.

So before you flash an untested board, make sure you have another way in:

- **Working Wi-Fi.** An access point that you have used from a client, with its settings kept on the upgrade
  (the default of `sysupgrade` and of LuCI's "Keep settings"). Wi-Fi does not go through the switch, so you can
  still log in and flash another image. After a fresh install OpenWrt's Wi-Fi is off, so do this before flashing
  the kit, not after.
- **And/or a recovery path that does not need OpenWrt:** a serial console, or the bootloader's own recovery
  (CFE's TFTP or web recovery, Netgear's nmrp, the ASUS rescue mode), which works whatever the image does.

If you combine this kit with the b43-next kit on a board, the wired ports and Wi-Fi both change in one
upgrade: on the three tested routers that is fine, on anything else flash one kit at a time.

**Going back.** A regular OpenWrt image flashed over this kit's, with settings kept, works: tested on the R6400
v1 (2026-11-21). The switch comes back on its old CPU port with the regular tag, the user ports keep their
names (`lan1` to `lan4`, `wan`), so the network configuration fits, and the WAN came up. The RPS script and
irqbalance go with the image. A firewall with hardware offloading still on loads without errors.

If you try the kit on another board, please report what you see, working or not, with the output of
`dmesg | grep -iE "b53|bgmac|flow accelerator"` and `cat /sys/class/net/eth*/dsa/tagging`.

## Contents

| File | What |
|---|---|
| `patches/3-FA-1-flow-accelerator-openwrt-26789.patch` | [openwrt/openwrt#26789](https://github.com/openwrt/openwrt/pull/26789) at 896e5157b4, on main 8966964a68 (Linux 6.18.67): port 8 as the CPU port (376, strrs, formerly #25131), bcm53xx packet steering on the user ports' conduit, moving ports between CPU ports (703, Rosen Penev, with strrs's bridge-address checks), the FA driver (our 721-731, strrs's 750-759), strrs's preinit hook that switches the FA's tag on (`/lib/preinit/99_20_flow_accel`), b53 finding the FA by the chip id (762), the RT-N18U (379, 382, strrs), the EA6900's port 5 for the traps (329), the WAN MAC from nvram on the EA6900 and R6400 (383) and PPPoE kept in software (760) |
| `patches/3-FA-2-flow-accelerator-on-all-boards.patch` | kit only: 377, port 5 back as a second CPU port on 32 boards; without it only the RT-N18U and the EA6900 get the FA |
| `patches/3-FA-4-irqbalance-enable.patch` | switches irqbalance on when it is installed (the package installs disabled) |
| `patches/3-FA-5-wifi-rps-hotplug.patch` | a hotplug script that switches RPS on for the Wi-Fi AP interfaces, see [below](#rps-on-for-the-wi-fi-interfaces) |
| `patches/3-FA-7-packet-steering-interrupt-cpu.patch` | packet steering with software offloading hands `eth2`'s packets to the CPU that does not take its interrupt, instead of always to CPU1: the second commit of [openwrt/openwrt#26806](https://github.com/openwrt/openwrt/pull/26806), in #26789's form |
| `patches/3-FA-8-fixed-irq-layout.patch` | `/etc/init.d/irq-layout`: `eth2` and the 2.4 GHz radios on core 1, the 5 GHz radios on core 0, kept out of irqbalance, see [below](#a-fixed-layout-for-the-wi-fi-and-ethernet-interrupts) |
| `patches/3-FA-9-ea6700.patch` | port 5 as the second CPU port on the Linksys EA6700 (378), as 329 does on the EA6900. Only for a tree that has the EA6700, from the [b43-next kit](../b43-next-build-kit/) or [openwrt/openwrt#28176](https://github.com/openwrt/openwrt/pull/28176); `apply.sh` skips it otherwise. It only helps if the switch has the flow accelerator: one EA6700 seen so far has switch revision 2, which does not, and its traffic stays in software ([how to check](../northstar-fa/README.md)) |
| `diffconfig` | all bcm53xx devices in one multi-profile build; LuCI, irqbalance |
| `gro-off.sh` | optional: GRO off on the switch ports, for faster software flow offloading (also PPPoE with the FA on); not built in, see [below](#gro-off-for-software-flow-offloading) |
| `apply.sh` | applies the patches to an OpenWrt tree and adds the diffconfig to its `.config` |

## Build

Applies to OpenWrt main 4c0619be56 (2026-12-12, Linux 6.18.67); see [Tested](#tested). Build from main 601457984e
(2026-12-12) or later: it has the `nvram commit` fix (openwrt/openwrt#26981), which used to be kit 0.

    git clone https://git.openwrt.org/openwrt/openwrt.git && cd openwrt
    /path/to/b43-next-build-kit/apply.sh .       # optional: b43-next Wi-Fi
    /path/to/bcm53xx-performance-kit/apply.sh .
    ./scripts/feeds update -a && ./scripts/feeds install -a
    make defconfig && make -j$(nproc)

**By hand instead of `apply.sh`:** `patch -p1 --no-backup-if-mismatch < file` for each patch in name order (leave out `3-FA-9` if the tree has no
EA6700), then add the diffconfig
lines to `.config`. The kit needs OpenWrt main with Linux 6.18.67 (2026-12-12, 8966964a68, or later): the kernel patches are
refreshed for it, and 725 follows its change to tag_brcm. With all kits
copied into one folder, every `*.patch` in name order gives the same tree as the three `apply.sh` runs.

The diffconfig builds all bcm53xx devices (`CONFIG_TARGET_ALL_PROFILES`). For a single device, select it in
`make menuconfig` instead (Target Profile: Multiple devices, then the device), keeping "Use a per-device root
filesystem that adds profile packages" on. Images: `bin/targets/bcm53xx/generic/`.

## Flow accelerator

The Northstar SoCs have a flow accelerator between the CPU and switch port 8. Once a connection is set up, the
accelerator forwards it itself (IPv4 routed and with NAT, routed IPv6, also over a VLAN-tagged WAN), and the CPU
stays idle. Switch it on in LuCI, Network > Firewall > General Settings, Routing/NAT Offloading: software **and**
hardware flow offloading (`flow_offloading=1` and `flow_offloading_hw=1` in `/etc/config/firewall`), save, and
**reboot**: the tag can only change while the switch's ports are down, so the boot does it, not the firewall.
Switching it off works at once for the flows (they go back to software), and the next boot takes the
accelerator out of the path. Check after the reboot: `dmesg | grep "flow accelerator tag"` shows "switched ... to
brcm-prepend", and `grep -c HW_OFFLOAD /proc/net/nf_conntrack` counts offloaded connections during traffic.

**Which boards.** 376 makes port 8 the CPU port of 30 boards; 377 adds port 5 back as a second CPU port on 32
boards, all those where port 5 is free (the list is in the patch). The switch boots with the regular tag. With
both offloading options on, strrs's preinit hook switches it to the FA's prepended tag, once, before the network
starts. It needs two CPU ports, and b53 refuses the tag on a switch without the accelerator (switch revision 3 or
later, or a BCM47094, has it); in either case the hook keeps the regular tag and the FA stays out of the path. The
hook logs what it did: `dmesg | grep "flow accelerator tag"`. The tag in use: `cat /sys/class/net/eth2/dsa/tagging`
(`brcm-prepend` with the FA). The user ports stay on port 8; port 5 (eth0) only takes the frames that the FA must
not handle (TTL or hop limit 1, TCP FIN and RST). The RT-N18U and the EA6900 have port 5 in their own device trees
(379, 329).

Not changed: the RT-AC87U and RT-AC88U (port 5 has another use), the Meraki MR26 and MR32 (gmac0 off), the DWL-8610AP
(no switch), and the boards that keep port 5 as their only CPU port (several Luxul and Buffalo boards).

**2 Gbit/s on port 8 (080/081).** Every frame the FA forwards crosses port 8 twice. Florian Fainelli's two fixes,
in Linux v7.4 and since 6.18.66 in OpenWrt's kernel, run port 8 at 2 Gbit/s on every Northstar switch, as Broadcom's driver does.
Background: [egc112/Broadcom#6](https://github.com/egc112/Broadcom/issues/6). The commits:

| Fix | Upstream | In 6.18.66 |
|---|---|---|
| net: ethernet: bgmac: preserve forced 2.5 Gbps link speed | [d4f3d2c04624](https://git.kernel.org/torvalds/c/d4f3d2c04624854d27aa948cd7bfc9d946faaac5) | [8b234b4f7ea3](https://git.kernel.org/stable/c/8b234b4f7ea3c096c723026383cba3acff757940) |
| net: dsa: b53: restore the NSP IMP port 2 Gbps mode | [41af38324341](https://git.kernel.org/torvalds/c/41af38324341df9d769641d6485abb67fd5209ed) | [a9c82f128bef](https://git.kernel.org/stable/c/a9c82f128befaae1db1994906a10772e3bc20b46) |

OpenWrt main has them since [b37e338a57](https://github.com/openwrt/openwrt/commit/b37e338a57) "kernel: bump 6.18 to 6.18.66"
(2026-12-03).

**PPPoE (760).** The FA cannot add or remove a PPPoE header: connections over a PPPoE WAN stay in the software
flowtable (both directions), and conntrack shows them as `[OFFLOAD]`, not `[HW_OFFLOAD]`.

**Moving a port to the other CPU port** (`ip link set wan type dsa conduit eth0`): only for tests and tuning,
nothing does it by itself. A bridged port cannot move alone; b53 refuses with `EBUSY` (703, strrs), because the
bridge's address can reach the CPU through one CPU port only. A standalone port such as the WAN can move when it
has a MAC address of its own in the device tree; otherwise it would take its new conduit's address, which is the
LAN's, and that move is refused too. The RT-N18U, R6400 and EA6900 (382, 383) and several boards in Linux itself
have that address.

Limits: Wi-Fi traffic is not accelerated (the radios do not sit behind port 8); PPPoE and NAT66 stay in software;
the accelerator counts packets, not bytes, so byte counters of offloaded connections stop growing.

## RPS on for the Wi-Fi interfaces

On these two-core routers a radio's interrupt thread receives the frames and also forwards them (bridge, Ethernet)
on the same CPU; at full 5 GHz speed that CPU is the limit. RPS hands the forwarding to the other CPU. bcm53xx's
`/usr/libexec/platform/packet-steering.sh` replaces the generic script and sets only the conduit and `br-lan`, and
packet steering does not run again when `wifi` creates the AP interfaces. `3-FA-5` adds
`/etc/hotplug.d/net/30-wifi-rps`, which sets RPS per AP interface to the CPU that does not take the radio's
interrupt. Check with `cat /sys/class/net/phy*-ap*/queues/rx-0/rps_cpus`: 1 or 2, not 0. Until
[openwrt/openwrt#26806](https://github.com/openwrt/openwrt/pull/26806) and
[openwrt/openwrt#26655](https://github.com/openwrt/openwrt/pull/26655) are merged, this script does the job.

Measured on the R6400 v2 (5 GHz VHT80, b43-next, MT6000 client, 2026-11-19): upload 365 to 398 Mbit/s, download
319 to 349, and no "RX descriptor underrun".

## A fixed layout for the Wi-Fi and Ethernet interrupts

Without irqbalance, bcm53xx handles Ethernet and both radios on core 0 and core 1 gets none. On the EA6900 a
busy 5 GHz radio then left so little time for the 2.4 GHz radio that its receive ring overflowed: for 30 to 90
seconds it acknowledged nothing, and a client that checked the link disconnected. That is why `3-FA-4` switches
irqbalance on.

irqbalance places the radios on a core each, but it leaves `eth2`, the interface the switch hangs off with the CPU on
port 8 (on these routers both the LAN ports and `wan`), where it is, which on these routers means core 0. It judges
load by the interrupt count, and `eth2` raises few interrupts even when it is the busiest thing on the router: at
full speed its receive work (softirq) takes a whole core. irqbalance does not react to that. On the R6400 v2
(2026-12-24) it kept `eth2` and the 5 GHz radio together on core 0 through every load below, core 0 at up to 99 % and
core 1 at 20-77 %, also with its interval cut from 10 s to 1 s (`-t 1`): not one move in 126 one-second samples. On
the EA6900 that choice took a 5 GHz download from a LAN host from about 360 to about 310 Mbit/s (b43-ac-wip,
2026-11). Nor is its choice fixed: after a radio was restarted on the R6400 v1 (2026-12-21), irqbalance put the
2.4 GHz radio on core 0 with `eth2` and the 5 GHz radio alone on core 1. With both radios busy the 2.4 GHz radio then
fell about ten times behind (downloads of 9 to 15 Mbit/s instead of 106 to 122) and left 43 to 48 % of a client's
frames unacknowledged.

### Which layout for which use

**In short,** with the layouts of the tables below (A is what the kit sets):

| Router | Advice |
|---|---|
| R7000 | keep A |
| R6400 v1 and v2 | keep A for the highest speed; choose D if 2.4 GHz downloads matter while the 5 GHz radio is busy |
| EA6900 and the others | not measured; keep A, and try D if 2.4 GHz downloads stall while the 5 GHz radio is busy |

D is set as in [Another layout by hand](#another-layout-by-hand).

Measured on 2026-12-30 with the same clients and the same test on three routers: 5 GHz ch 36 VHT80 and 2.4 GHz ch 11 HT40,
a three-stream client on each, TCP to and from a LAN host. The R7000 and the R6400 v2 ran OpenWrt main r39914 with b43-next
4c9782cf, the R6400 v1 OpenWrt main r39755 with b43-next of a day earlier, all with the airtime patch and receiving
without a copy. Mbit/s as 5 GHz + 2.4 GHz = total, the average of six runs (downloading) or three runs (uploading) of 20 s:

| | A: `eth2` + 2.4 GHz on core 1, 5 GHz on core 0 (`3-FA-8`) | D: `eth2` alone on core 1, both radios on core 0 | B: `eth2` + 5 GHz on core 0, 2.4 GHz on core 1 |
|---|---|---|---|
| R7000, both radios downloading | **434 + 57 = 491** | 381 + 96 = 478 | 304 + 147 = 450 |
| R6400 v2, both radios downloading | **358 + 19 = 377** | 288 + 76 = 364 | 169 + 173 = 343 |
| R6400 v1, both radios downloading | **351 + 5 = 356** | 294 + 37 = 331 | 188 + 125 = 313 |
| R7000, both radios uploading | **496 + 213 = 709** | 482 + 126 = 608 | 309 + 242 = 551 |
| R6400 v2, both radios uploading | **388 + 174 = 562** | 332 + 133 = 465 | 233 + 244 = 477 |
| R6400 v1, both radios uploading | **343 + 155 = 498** | 283 + 136 = 420 | 207 + 270 = 477 |

- A gives the highest total on all three.
- On the R6400 v1 in A, the 2.4 GHz download stayed below 10 Mbit/s for nearly the whole run. In another series on the same
  day it got 17 to 28 Mbit/s. On the v2 and the R7000 it never fell below 10 Mbit/s for a whole second.
- The processor speed alone does not explain the difference: the R7000 and the R6400 v2 both run at 1000 MHz, the R6400 v1 at
  800 MHz. The memory runs at 800 MHz on the R7000 and at 533 MHz on both R6400s, which may be the reason; that is not proven.

The rest of this section has older and more detailed measurements, with other traffic, on the R6400 v2 and v1.

Whatever shares a core with `eth2` gets what `eth2` leaves over, and under full load that is little. With two cores
and three busy interrupts one of the radios has to share, so there is no layout that is best for everything. Measured
on the R6400 v2 (2026-12-24, b43-next, 5 GHz ch 149 VHT80 with a three-stream client, 2.4 GHz ch 11 HT20, software +
hardware flow offloading, GRO off on `wan`), Mbit/s, the range over two to four runs of 30 s:

| | A: `eth2` + 2.4 GHz on core 1, 5 GHz on core 0 (`3-FA-8`) | B: `eth2` + 5 GHz on core 0, 2.4 GHz on core 1 (irqbalance's choice) | D: `eth2` alone on core 1, both radios on core 0 |
|---|---|---|---|
| 5 GHz TCP download through NAT | 458-524 | 458-470 | 461-471 |
| the same, with a light 2.4 GHz load (5 Mbit/s + 50 pings/s) | 472-519 | 409-437 | 435-437 |
| ↳ 2.4 GHz ping, median | 8-25 ms | 2-3 ms | 6-7 ms |
| both radios downloading through NAT (5 + 2.4 GHz) | 414-486 + 42-78 | 315-335 + 94-128 | 362-366 + 85-87 |
| both radios downloading from a LAN host (5 + 2.4 GHz) | 364-388 + **2-22** | 217-256 + 75-128 | 281-284 + 77-79 |
| 5 GHz UDP download through NAT, 600 Mbit/s offered | 554-579 | **292-345** (42-51 % lost) | 422-474 |
| 5 GHz UDP download from a LAN host, 600 Mbit/s offered | 417-430 | **111-125** (76-79 % lost) | 414-424 |
| the UDP download with the light 2.4 GHz load, through NAT | 500-550 | 156-202 | 366-368 |
| ↳ 2.4 GHz ping, median / 99th percentile | 53-116 / 220-350 ms | 2-4 / 9-12 ms | 17-34 ms / 0.85-1.04 s |

- **A** (the default): the most 5 GHz throughput in every case, and the only layout that keeps it when more is sent
  than the radio can carry (a UDP stream above its rate). The 2.4 GHz radio pays: its ping goes up as soon as the 5 GHz
  radio is busy, and with both radios downloading from the LAN it got only 2 to 22 Mbit/s. The R6400 v1 does the same
  under full load (9 to 21 Mbit/s, see [below](#the-same-on-the-r6400-v1)); under a different load, on 2026-12-21, its
  2.4 GHz radio kept 106 to 122 Mbit/s.
- **B**: the 2.4 GHz radio stays responsive (2 to 4 ms) whatever the 5 GHz radio does, and gets the most when both
  download. The 5 GHz radio loses 7-15 % with TCP, and collapses when more UDP is sent to it than it can carry (to about
  110 Mbit/s from a LAN host, most of it lost). On the R6400 v1 (2026-12-19) a UDP download went from 145 to 439 Mbit/s
  when the 5 GHz radio was moved off `eth2`'s core. TCP adapts its rate and does not get there.
- **D**: in between. Neither radio waits behind `eth2`, but they share a core: with both busy the 5 GHz radio loses
  10-25 %, the 2.4 GHz radio is not starved, and its ping stays lower than in A but has long outliers (up to 1.4 s)
  under the UDP overload.

So: mainly 5 GHz, or the highest throughput: A. Clients on 2.4 GHz that need a quick answer (calls, games) while the
5 GHz radio is busy, with mostly TCP traffic: B, pinned rather than left to irqbalance, so that a radio restart cannot
move the 2.4 GHz radio onto `eth2`'s core. D if neither may fall far behind.

#### The same on the R6400 v1

Measured on 2026-12-25 with b43-next main 78c3cfd plus the airtime patch of
[b43-next#175](https://github.com/aleferri/b43-next/issues/175), 5 GHz ch 36 VHT80 with a three-stream client, 2.4 GHz
ch 11 HT40, software + hardware flow offloading on, GRO off on `wan`. Mbit/s, the range over two to six runs of 15 to 22 s:

| | A: `eth2` + 2.4 GHz on core 1, 5 GHz on core 0 (`3-FA-8`) | B: `eth2` + 5 GHz on core 0, 2.4 GHz on core 1 | D: `eth2` alone on core 1, both radios on core 0 |
|---|---|---|---|
| 5 GHz TCP download through NAT | 445-475 | 409-412 | 418-428 |
| both radios downloading through NAT (5 + 2.4 GHz) | 447-460 + 15-21 | 204-209 + 223-228 | 328-341 + 69-93 |
| both radios uploading through NAT (5 + 2.4 GHz) | 276-304 + 87-109 | 104-108 + 255-268 | 187-238 + 111-154 |
| 5 GHz UDP download through NAT, 600 Mbit/s offered | 509-551 | **135-140** | 467-507 |
| 5 GHz TCP download from a LAN host | 363-365 | 331-334 | 363 |
| both radios downloading from a LAN host (5 + 2.4 GHz) | 327-342 + 9-20 | 120-132 + 209-221 | 263-277 + 66-74 |
| ↳ 2.4 GHz ping, average / highest | 51-54 / 109 ms | 18-20 / 32 ms | 18-24 / 42 ms |
| ↳ 5 GHz ping, average / highest | 22-23 / 24 ms | 32-37 / 62 ms | 13-15 / 54 ms |
| 5 GHz UDP download from a LAN host, 600 Mbit/s offered | 394-398 | **131-137** | 393-395 |

The v1 shows the same picture as the v2: A has the most 5 GHz throughput and the highest total when both radios
download, and B collapses under too much UDP. The CPU (800 MHz) is the limit: with both radios downloading through NAT in
layout A, core 1 is 99 % busy, nearly all of it softirq, and core 0 93-94 %. When the 2.4 GHz clients of a v1 are busy
too, D is worth a try: about 80 instead of 18 Mbit/s for them, for about 25 % less on 5 GHz. The ping was not measured
under the UDP overload that gave the long outliers on the v2.

### What 3-FA-8 does

`3-FA-8` sets layout A at boot, with `/etc/init.d/irq-layout`: `eth2` and the 2.4 GHz radios on core 1, the
5 GHz radios on core 0. It finds `eth2` by name and each radio through the PCI device it sits on, and takes the
band from `iw phy`, so it does not depend on interrupt numbers or on which PCIe slot holds which band. It keeps
trying for up to two minutes in the background, because the radios' interrupts only appear once their driver has
loaded. It adds the interrupts to irqbalance's `banirq` list (and restarts irqbalance when that list changes),
so that irqbalance leaves them alone, also after a radio or the driver is restarted; irqbalance still places all
other interrupts. Each step is logged:

```
$ logread -e irq-layout
irq-layout: irqbalance leaves 36 44 45 alone
irq-layout: eth2: irq 36 -> mask 2
irq-layout: phy0: irq 44 -> mask 2
irq-layout: phy1: irq 45 -> mask 1
```

The first line only appears at the boot that changes the `banirq` list; after that the list is already there.

A pin can fail or be undone while a radio's driver is still requesting its interrupt at boot (once on the R6400 v1,
2026-12-23: the 5 GHz radio kept mask 3 and no line was logged for it). Since 2026-12-23 the script therefore checks
every mask every 2 seconds for a minute and pins again what is not right, with `phy1: irq 45 was back at mask 3,
pinned again` in the log; a pin that still fails after that minute is logged as `NOT pinned`, with the error.

### Another layout by hand

The layout is set by three values in `/etc/init.d/irq-layout` on the router (mask 1 is core 0, mask 2 is core 1):
the `2` in `pins="$eth:2:eth2"` is `eth2`'s core, the `mask=1` line the 5 GHz radios' and the `mask=2` line the
2.4 GHz radios'. As the image has it (layout A):

```sh
	[ -n "$eth" ] && pins="$eth:2:eth2"
	...
		if iw phy "$p" info | grep -qE '\* 5[0-9]{3}(\.[0-9])? MHz'; then
			mask=1
		else
			mask=2
		fi
```

For layout B, `eth2` on core 0 with the 5 GHz radios:

```sh
sed -i 's/pins="$eth:2:eth2"/pins="$eth:1:eth2"/' /etc/init.d/irq-layout
```

which leaves

```sh
	[ -n "$eth" ] && pins="$eth:1:eth2"
	...
			mask=1
		else
			mask=2
```

For layout D, the 2.4 GHz radios on core 0 with the 5 GHz radios and `eth2` alone on core 1:

```sh
sed -i 's/^\([[:space:]]*\)mask=2$/\1mask=1/' /etc/init.d/irq-layout
```

which leaves

```sh
	[ -n "$eth" ] && pins="$eth:2:eth2"
	...
			mask=1
		else
			mask=1
```

Check the result with `grep 'eth:.:eth2\|mask=[12]$' /etc/init.d/irq-layout`. Back to layout A, as the image has it:

```sh
cp /rom/etc/init.d/irq-layout /etc/init.d/irq-layout
```

Then reboot, or stop the copy of the script that may still be running and start the changed one:

```sh
kill $(pgrep -f /etc/init.d/irq-layout) 2>/dev/null
service irq-layout restart
```

The script keeps checking the masks for a minute after it starts, and an old copy that is still checking would put
back the old masks while the new one sets the new ones. `logread -e irq-layout` shows the new masks (`eth2: irq 36 ->
mask 1` for layout B), and `cat /proc/irq/<n>/effective_affinity` gives 1 for core 0 and 2 for core 1. A sysupgrade
without `-c` brings back layout A, as it replaces the script: make the change again after one.

To give the interrupts back to irqbalance (layout B on these routers, but not pinned):

```sh
service irq-layout disable
uci delete irqbalance.irqbalance.banirq && uci commit irqbalance
service irqbalance restart
```

## GRO off for software flow offloading

**In short:** with software flow offloading, switching GRO off on the WAN switch port makes downloads through the
router 35-75 % faster, with plain IP, PPPoE and PPPoE on a VLAN alike. `gro-off.sh lan` does the same for
uploads, at the price of slower TCP from the LAN to the router itself. Without flow offloading, GRO off makes the
router **slower**. Optional, not built in: try it and compare before and after on your own connection.

**Why.** GRO (generic receive offload) merges the packets of a TCP or UDP stream into larger ones as they are
received, so that the rest of the stack handles fewer, bigger packets. Before merging, GRO must check each
packet's checksum. The Northstar Ethernet controller (bgmac) cannot check receive checksums in hardware, so the CPU
reads every byte of every packet: on the R6400 v2 at about 570 Mbit/s that was 26 % of the busy CPU
(`csum_partial` in `perf`). With flow offloading the merged packets save little, because the flowtable already
forwards each packet with one lookup; the checksum work then costs more than the merging saves. Without flow
offloading every packet goes through the whole firewall, and there the merging does pay off.

**Which port.** GRO runs on the switch port where the traffic comes in: `wan` for downloads, `lan1` to `lan4` for
uploads. Not on `eth2` (DSA does GRO per switch port, so the conduit's setting makes no difference, measured) and
not on a VLAN device: with a VLAN WAN (`wan.7`, common with PPPoE), GRO handles the VLAN tag on `wan` itself, so
`ethtool -K wan.7 gro off` changes nothing and `ethtool -K wan gro off` is the one (measured on the EA6900, PPPoE on
VLAN 7). Not on the PPPoE interface either (`pppoe-wan`): the flowtable takes the PPPoE header off at `wan`.

**Fraglist GRO does not change this.** OpenWrt switches fraglist GRO on by default (`rx-gro-list`, its kernel
patch `hack-6.18/600-net-enable-fraglist-GRO-by-default.patch`), and the kernel (6.18: `tcp4_check_fraglist_gro()`) uses it for TCP
connections that do not end on the router: their packets are chained instead of merged, so forwarding only has to
split the chain again, while traffic for the router itself still gets normal GRO. That is better than plain GRO
for forwarded traffic (uploads +28 to +43 %), but GRO off is still more than 50 % faster (measured 2026-12-05, below).
`ethtool -k lan1 | grep rx-gro-list` shows it.

**With hardware offloading (the FA) on.** Connections in the FA never reach the CPU, so GRO makes no difference
for them. But PPPoE connections stay in software (760), and for those GRO off helps as much as without the FA.

**By hand**, to try it (lost at the next reboot):

    apk add ethtool                    # opkg install ethtool on 24.10
    ethtool -K wan gro off             # downloads
    ethtool -K lan1 gro off            # uploads: each LAN switch port (lan1 ... lan4), see the drawbacks
    ethtool -k wan | grep generic-receive-offload
    ethtool -K wan gro on              # back

**With the script**, at every boot: copy `gro-off.sh` to the router as `/etc/gro-off.sh`, install `ethtool`, and
add a line to `/etc/rc.local` (LuCI: System > Startup > Local Startup) above the `exit 0`:

    sh /etc/gro-off.sh          # GRO off on the WAN switch port (downloads)
    sh /etc/gro-off.sh lan      # also on the LAN switch ports (uploads too; see the drawbacks)

`sh /etc/gro-off.sh status` shows GRO per switch port and the flow offloading setting; `sh /etc/gro-off.sh on`
switches GRO back on everywhere. The script finds the switch ports itself (the interfaces whose lower device is a
DSA conduit) and takes the WAN's switch port from the `wan` interface's device, without a VLAN suffix (`wan.7` ->
`wan`), so PPPoE and a VLAN WAN need nothing extra. When flow offloading is off it does nothing and says why
(`force` overrides that); with hardware offloading on it runs, because that always has software offloading on
as well. It logs to the system log (`logread -e gro-off`).

**Drawbacks and limits:**

- **Only with flow offloading.** Without it, GRO off costs 10-22 % (R6400 v2 download 472 -> 426, upload 419 ->
  362; EA6900 download 445 -> 348 Mbit/s). The script therefore does nothing unless software flow offloading is on.
  If you switch offloading off later, run `sh /etc/gro-off.sh on` (or reboot).
- **`lan`: slower TCP to the router itself, on the EA6900.** GRO also serves traffic that ends on the router.
  With GRO off on the LAN ports, a transfer from a LAN PC to the router (a USB disk shared with Samba, a file
  uploaded in LuCI) went from 477-513 to 426-432 Mbit/s on the EA6900 (-12 to -17 %; -22 % in an earlier run);
  from the router to the PC nothing changed. On the R6400 v2 it made no difference (about 420 either way: there
  the router's own receiving is the limit). Without `lan` the only traffic affected is TCP from the internet to
  the router itself (package lists, block lists): not measured, but rarely large.
- **`lan` only pays off with a fast upload.** With the default GRO (fraglist), forwarded uploads reach about
  560-580 Mbit/s in software, so `lan` speeds up only an internet connection whose upload is faster than that.
  Below it, `lan` gains nothing and still costs the transfers to the router (on the EA6900).
- **Packet steering adds to it.** With software offloading, bcm53xx's packet steering (LuCI: Network >
  Interfaces > Global network options > Packet Steering) hands the forwarding of `eth2`'s packets to the other
  CPU. Downloads then reached 941 Mbit/s plain and 904 over PPPoE on the R6400 v2, and 909-923 plain on the
  EA6900. Stock OpenWrt always picks CPU1, which puts both on one core when `eth2`'s interrupt is on CPU1 and then
  costs instead (EA6900: 735 without packet steering, 598 with). With this kit (`3-FA-7`) it picks the CPU that
  does not take `eth2`'s interrupt, so this cannot happen; `eth2`'s interrupt normally stays on CPU0 anyway, by
  default and with irqbalance. Packet steering is applied at boot and when the network or firewall reloads.
- **Not persistent by itself.** `ethtool` settings are gone after a reboot; that is why the script goes in
  `rc.local`.
- **Wi-Fi is not affected**, either way: the radios are not behind the switch.
- **Measured on two routers**, both with this kit's image (OpenWrt main r38607): the R6400 v2 (BCM47094) and the
  EA6900 (BCM4708). The cause is the same bgmac driver on every Northstar router and stock OpenWrt, but other
  boards and a stock image were not measured.

**Measured**, 2026-12-01, TCP through NAT with iperf3 from a PC on the LAN, Mbit/s, software flow offloading
(hardware off), packet steering off unless noted:

| | GRO on | GRO off on `wan` | GRO off on `wan` + `lan1`-`lan4` |
|---|---|---|---|
| R6400 v2, download | 565-570 | 833-842 | 847-855 |
| R6400 v2, upload | 489-505 | 490 | 692-732 |
| R6400 v2, download, with packet steering | 586 | 941 | |
| R6400 v2, PPPoE download | 519-550 | 807-920 | 835 |
| R6400 v2, PPPoE download, with packet steering | 561 | 904 | |
| R6400 v2, PPPoE upload | 509-521 | 505-511 | 808 |
| R6400 v2, UDP download (1 stream / PPPoE, 3 streams) | 593 / 575 | 887 / 877 | |
| EA6900, download | 536 | 739 | 743 |
| EA6900, download, with packet steering on the other core | | 909-923 | |
| EA6900, upload | 464 | 468 | 643 |
| EA6900, PPPoE download | 521 | 716 | 719 |
| EA6900, PPPoE upload | 473 | 477 | 631 |
| EA6900, FA on: plain download (`[HW_OFFLOAD]`) | 941 | 941 | |
| EA6900, FA on: PPPoE download (`[OFFLOAD]`) | 516-518 | 711-714 | |
| EA6900, FA on: PPPoE on VLAN 7 download | 506-507 | 691-693 (`wan.7` off: 504-506) | |

**Measured**, 2026-12-05, the LAN ports only (`wan` GRO off throughout), OpenWrt main r38722, software flow
offloading (hardware off), TCP from a PC on `lan1`, 20 s per run, two rounds, Mbit/s:

| LAN ports | GRO off | GRO on with fraglist (the default) | GRO on, fraglist off |
|---|---|---|---|
| R6400 v2, upload through NAT | 736 / 909 | 560 / 582 | 405 / 391 |
| R6400 v2, PC to the router | 413 / 420 | 422 / 423 | 431 / 419 |
| EA6900, upload through NAT | 658 / 847 | 572 / 558 | 441 / 444 |
| EA6900, PC to the router | 426 / 432 | 513 / 477 | 495 / 498 |

Downloads through NAT were 887-937 Mbit/s in every column on both (they come in on `wan`). The first "GRO off"
upload of each router was lower than the second (the first run after switching to software offloading). The
router to the PC: 403-497 Mbit/s, no difference between the columns. "PC to the router" is `iperf3` to a server on the router itself.

PPPoE: the server was another OpenWrt host on the WAN side (`pppoe-server`, kernel mode), checked with a capture on
`wan` (PPPoE session frames) and conntrack (`[OFFLOAD]`). UDP with three parallel streams, because one stream from
that host could not send faster than about 460 Mbit/s.

## Testing the throughput, and what to expect

Measure the routing through the router, not the router itself: run [iperf3](https://iperf.fr/iperf-download.php)
between a PC on the WAN side (or a second router acting as WAN) and a PC wired to the LAN, both on Ethernet. iperf3
on the router itself uses the router's CPU for the test traffic and measures that, not the forwarding. On one PC run
`iperf3 -s`; on the other `iperf3 -c <server> -t 30` and with `-R` for the other direction. For Wi-Fi, test from a
Wi-Fi client to a wired LAN PC, see [Testing the Wi-Fi throughput](../b43-next-build-kit/README.md#testing-the-wi-fi-throughput)
in the b43-next kit.

**What to expect** (wired, one TCP stream, IPv4 with NAT):
- **Hardware flow offloading (the FA):** gigabit line rate, about 940 Mbit/s each way and both ways at once, with
  the CPU idle (0-4 %). Measured on the R7000, R6400 v1/v2 and EA6900, see [Tested](#tested).
- **Software flow offloading only:** clearly below line rate, limited by the CPU (about 520-580 Mbit/s on these
  boards); switching GRO off on the WAN port makes downloads 35-75 % faster, see
  [GRO off](#gro-off-for-software-flow-offloading).
- **No flow offloading:** slower again, every packet goes through the full network stack.
- Not accelerated by the FA, also with hardware offloading on: PPPoE (stays in the software flowtable), NAT66, and
  Wi-Fi traffic (the radios do not sit behind the switch).

**Hardware flow offloading only works when:**
- the SoC's switch has the accelerator: switch revision 3 or later, or a BCM47094; on older ones b53 refuses the
  accelerator's tag and the traffic stays in software;
- the board has the CPU port patches (376: port 8 as CPU port, 377: port 5 as second CPU port) or, as the RT-N18U and
  EA6900, port 5 in its device tree: the FA needs two CPU ports, see [Which boards](#flow-accelerator);
- it is switched on in LuCI, **Network > Firewall > General Settings > Flow offloading type**: hardware flow
  offloading (in `/etc/config/firewall`: `option flow_offloading '1'` and `option flow_offloading_hw '1'`), saved,
  and then the router is **rebooted**. Without the reboot the FA is not in the path, even with the option on.

**Check that the FA is on and working** (after the reboot):
- `dmesg | grep "flow accelerator"`. Good: `flow accelerator tag: switched eth0 eth2 to brcm-prepend for hardware
  flow offloading` (the conduits may differ) and the bgmac line `flow accelerator in the path (prepended tag)`. If
  it says `keeping brcm` or `back to brcm`, the FA is not used; the rest of the line says why (for example
  `... is the only CPU port, the traps need a second one`, or `the switch refused brcm-prepend`).
- `cat /sys/class/net/eth2/dsa/tagging` shows `brcm-prepend` (with the FA) instead of `brcm`.
- During a transfer through the router: `grep -c HW_OFFLOAD /proc/net/nf_conntrack` counts the connections the FA
  carries. `[OFFLOAD]` instead of `[HW_OFFLOAD]` means software flow offloading only (no reboot yet, PPPoE, or the
  FA not in the path). The CPU (`top`) stays almost idle during a gigabit transfer.
- The FA counts packets, not bytes: byte counters of offloaded connections stop growing, which is expected.

## How this kit is made, and why

**Three kits.** b43-next (Wi-Fi, on its way into OpenWrt via openwrt/openwrt#26717) and the flow accelerator
(every Northstar router, whatever its Wi-Fi driver) are separate kits since 2026-11-21. Since 2026-11-23 the
EA6900 board support was a kit of its own; since 2026-12-03 the board is in OpenWrt main and that kit is gone.
The third kit is now the nvram fix kit, which every build needs. The numbers in the file names (`0-` nvram fix,
`2-` b43-next, `3-` FA) give the order in which the kits must be applied, also when all patches are applied from
one folder in name order.

**#26789 as it is.** `3-FA-1` is the PR at 896e5157b4, rebased onto main 8966964a68 for Linux 6.18.67: every
commit refreshed, and 725 adapted to 6.18.67's tag_brcm (see the top of this page). From 2026-11-23 to 2026-12-03 the PR's EA6900 parts (329 and the EA6900
half of 383) were a separate `3-FA-6-EA6900.patch`, so that the kit applied without the board. Everything of the
kit's own comes on top, as separate patches.

**Port 8 as the CPU port, port 5 as the trap port.** The accelerator sits between gmac2 and switch port 8, so
traffic has to go through port 8 for it to be used; 376 does that for 30 boards and disables port 5. But the
accelerator must not forward every frame: TTL or hop limit 1 (the router has to answer those) and TCP FIN and RST
(conntrack has to see the end of a connection). b53 redirects those frames to a second CPU port, port 5 (gmac0,
eth0). 377 enables port 5 again, with a fixed link, on every board where it is free. The user ports stay on port
8: b53 prefers port 8 as the default CPU port.

**The tag is switched at boot, not set in the device trees.** The accelerator only works with the prepended
Broadcom tag. A device tree can ask for it with `dsa-tag-protocol = "brcm-prepend"`, as #26789 did at first for
the RT-N18U and the EA6900. But on a switch without the accelerator (Broadcom's driver counts it present from
switch revision 3 on, and on every BCM47094), b53 refuses that tag, and DSA then rejects the whole switch tree:
the router has no network at all, failsafe included. Earlier versions of this kit had b53 pick the tag itself
(734). Since 2026-11-23 strrs's preinit hook in #26789 does it, only when hardware flow offloading is on: it
switches the conduits' tag at runtime, and when b53 refuses or the port 8 conduit does not open, it goes back to
the regular tag. A board without the accelerator just runs on port 8 with the regular tag, the FA is off unless
the user asks for it, and failsafe never switches.

Why this is worth a reboot: with the tag in the device tree, every boot of every user went through the FA,
also with hardware offloading off, and a switch that refused the tag took all wired ports down, failsafe
included. Now a router boots exactly as stock OpenWrt does until the user turns hardware offloading on; if the
switch then refuses the tag, the router keeps its network on the regular tag, and
failsafe always gets you in to turn it off. The price: the tag can only change while the switch's ports are
down, which is during the boot, so switching the FA on takes one reboot.

**2 Gbit/s on port 8 (080/081, Florian Fainelli).** Every frame the accelerator forwards crosses port 8 twice,
so 1 Gbit/s on port 8 is too little for line rate in both directions. Florian's two fixes (Linux v7.4, in OpenWrt's 6.18.66, commits listed above: bgmac keeps
the forced 2.5 Gbit/s speed in adjust_link, b53 forces 2000 with flow control on the CPU port) run port 8 at 2
Gbit/s on every Northstar switch. Download and upload at once through NAT, in Mbit/s:

| | port 8 at 1000 | port 8 at 2000 |
|---|---|---|
| R6400 v2 (BCM47094) | ~610 + ~640 | 930-935 + 946 |
| R6400 v1 (BCM4708) | 618-627 + 642-644 | 937-943 + 946 |
| EA6900 (BCM4708) | 279-292 + 906-907 | 879-907 + 933-937 |

On the R6400 v1 and the EA6900 both columns come from the same image, with only port 8's speed changed by a test
module; the R6400 v2's 1000 column is our earlier measurement with port 8 at 1 Gbit/s. Soaks at 2 Gbit/s, download
and upload at once (28 minutes on the R6400 v2, 30 on the EA6900), showed no link drops and no driver warnings.
One trap for testing: an old Windows 10 PC as a LAN host reset its link under the pause frames at 2 Gbit/s
(upload 0); a laptop on the same port did not.

**Testing it yourself.** The 2 Gbit/s needs no setting: any image with kernel 6.18.66 or later has it on every
Northstar switch, so `uname -r` is the check. The interface speed does not show it: `ethtool eth2` and
`/sys/class/net/eth2/speed` (eth2 is the CPU interface behind port 8) report the device tree's fixed 1000 Mbit/s
link, not port 8's real speed, which only a switch register holds.

To see the difference in throughput, run a download and an upload at the same time with **four hosts, two pairs**,
so that no host sends and receives at once:

| Pair | Sender | Receiver |
|---|---|---|
| download | WAN-side host A | LAN host C (`iperf3 -s`) |
| upload | LAN host D (`iperf3 -s`, reached with `-R`) | WAN-side host B |

- A and B in the network the router's WAN port is in, so the internet connection is not the limit; C and D on LAN
  ports; all four with a 1 Gbit/s link;
- hardware flow offloading on (Network → Firewall, "Routing/NAT Offloading");
- two port forwards on the router, for example WAN port 5201 to C and 5203 to D;
- start both at once: on A `iperf3 -c <router WAN address> -p 5201 -P 4 -t 50`, on B
  `iperf3 -c <router WAN address> -p 5203 -R -t 50`.

Expect about 930 + 940 Mbit/s, against roughly 620 + 640 with port 8 at 1 Gbit/s (the table above). Two
things do not show it: a speed test in one direction at a time (about 940 either way, with or without the fix),
and one host pair with `iperf3 --bidir`. A host that sends and receives at full rate at once holds back one
direction itself: one PC with `--bidir` gives about 930 + 450-500 here, while each direction alone is at line rate.

**PPPoE stays in software (760).** The accelerator cannot add or remove a PPPoE header. Without 760 the driver
took the direction from the WAN (the flowtable describes it as plain IP), whose entry never matched, and conntrack
showed `[HW_OFFLOAD]` for a connection that ran in software. 760 refuses both directions of a PPPoE connection.
Tested with IPv4, IPv6, a port forward and PPPoE on a VLAN (`wan.7`).

**The WAN MAC in the device tree only for the tested boards.** Normal operation does not need it: OpenWrt sets
the WAN address itself (`board.d/02_network`: nvram's `wan_hwaddr`, else the LAN address + 1). It only matters
when the WAN is moved to the other CPU port by hand, and without it b53 refuses that move, which is harmless.
Where the WAN address lives in nvram differs per board, so it is only set for boards we could check.

**RPS for Wi-Fi and irqbalance (3-FA-4, 3-FA-5).** irqbalance installs disabled; `3-FA-4` switches it on, so the
radio and Ethernet interrupts are spread over both CPUs; `3-FA-8` then pins `eth2` and the radios and keeps them
out of irqbalance, which places the rest. The Wi-Fi RPS hotplug script stays until
openwrt/openwrt#26806 and openwrt/openwrt#26655 are merged; then it can go.

**The diffconfig.** All devices (`CONFIG_TARGET_ALL_PROFILES`), with a per-device root filesystem, so each image
gets its own device packages; LuCI and irqbalance on top. No Wi-Fi driver of its own: each device keeps OpenWrt's.

**Left out on purpose.** Our private test modules (register dumps, the 2 Gbit/s test modules), the debug patches,
and our parked ARL guard for the conduit move (strrs's checks in 703 remove what triggered it).

## Tested

**2026-12-23, flashed**: these kit files with the b43-next kit, built on OpenWrt main a3f65f3c81 (Linux 6.18.68),
on the R6400 v1 and v2, the R7000 and the EA6900 (settings kept, then a power cycle): on all four `irq-layout` set
`eth2` (irq 36) and the 2.4 GHz radio (44) to mask 2 and the 5 GHz radio (45) to mask 1, irqbalance's `banirq` is
36 44 45, and after boot the interrupt counts grow on those cores only (the few on the other core are from before
the layout is set).

**2026-12-12, OpenWrt main 4c0619be56 (Linux 6.18.67)**: the nvram fix, b43-next (pinned at 44694c91f7) and FA kits
apply with their `apply.sh`; every kernel patch of the three applies to 6.18.67 without offsets or fuzz in the
bcm53xx patches, 725 in `brcm_tag_rcv_ll()`; with `3-FA-1` alone, on main 8966964a68, the kernel builds and the 70
Northstar DTBs give the same `W=1` warnings as without it.

**2026-12-12, flashed**: these kit files with the b43-next kit, built on OpenWrt main 4c0619be56 (Linux 6.18.67),
on the R6400 v2: IPv4 routed 917 Mbit/s up, 941 down, IPv6 routed 935 both ways, flows in `[HW_OFFLOAD]` and the CPU
90-100 % idle; after closed connections (FIN/RST, IPv4 and IPv6) no hardware entries are left after 3 s; bridged
between lan1 and lan2 (725) 922/942 at 95 % idle, TTL 1 pings answered, and the trapped frames of short TCP
connections arrive on port 5 while every connection completes.

**2026-12-04, flashed**: these kit files with the b43-next kit, built on OpenWrt main 22c74e201c (Linux 6.18.66),
on the R6400 v1 and v2:

- **The hook**, on both: "switched eth0 eth2 to brcm-prepend", accelerator in the path, traps to port 5.
- **TCP through the accelerator**, a LAN PC to a host on the WAN side, 20 s each way, upload / download, Mbit/s:
  R6400 v1 IPv4 937-941 / 941, IPv6 928 / 928; R6400 v2 IPv4 941 / 941, IPv6 928 / 928; `[HW_OFFLOAD]` at
  95-98 % idle CPU, the flows gone from conntrack 45 s after the runs (FIN/RST trap), no driver warnings.
  For IPv6 the WAN-side host needs a route back to the router's LAN prefix: without it its replies go through the
  upstream router and the IPv6 numbers drop to about 600 Mbit/s, which is the test set-up, not the router.
- **Multicast, tested for the first time** (R6400 v2): Linux 6.18.66 has b53's "Enable IGMP and MLD control packet
  CPU copies": the switch copies IGMP and MLD reports and queries to the CPU and still forwards them itself;
  with the accelerator in the path they reach the CPU through port 5 (the TTL-1 trap), none through port 8. A PC on lan1 joins 239.1.2.3 and ff15::1:2:3, a host on lan2 sends
  50 UDP datagrams to each group. With IGMP snooping on (and the bridge as querier) both groups are learned on lan1
  and offloaded to the switch (`bridge mdb`: `offload`), 50 of 50 arrive for each; with snooping off (OpenWrt's
  default) 50 of 50 as well. Every IGMP and MLD report of the PC arrives once at the CPU, through port 5, and once on
  lan2: no duplicates. No driver warnings.

**2026-12-04, OpenWrt main 22c74e201c (Linux 6.18.66)**: the nvram fix, b43-next (pinned at 80f18cd) and FA kits
apply with their `apply.sh`; every kernel patch applies to Linux 6.18.66 without offsets or fuzz; bgmac (with the
FA driver), b53 and tag_brcm compile with OpenWrt's bcm53xx kernel configuration, and the EA6900, R6400 v1 and v2
and R7000 device trees compile with port 5. The patches are the same as on 2026-12-03 apart from their line numbers,
without 080/081. Flashed: see the entry above.

**2026-12-03, 3-FA-6 folded into 3-FA-1**, OpenWrt main ae61105f7e: the nvram fix, b43-next and FA kits apply
with their `apply.sh`; every kernel patch applies to Linux 6.18.64 without offsets or fuzz in the bcm53xx patches;
the EA6900, R6400 v1 and R6400 v2 device trees compile with port 5 and the WAN MAC from nvram. The tree is the same
as with `3-FA-6`: the same 329 and the same two 383/385 hunks, now in one patch.

**2026-12-03**, OpenWrt main 3e2654d3e6 (with the EA6900 board): the nvram fix kit, the b43-next kit and this
kit apply from one flat folder in name order without offsets or fuzz, and the kernel patches apply without
offsets or fuzz (`make target/linux/prepare`); the kernel and the device trees compile, and the EA6900 DTB has port 5, port 8
and the WAN MAC from nvram. Not flashed with these exact files.

**These kit files, 2026-11-23**, OpenWrt main 194f70d6fd: the three kits apply alone, together and from one flat
folder in name order, with and without the EA6900 board kit; `make target/linux/refresh` leaves every patch
unchanged. Built with the b43-next and EA6900 board kits for the EA6900, R6400 v1 and v2, and flashed over the
previous kit with the settings kept:

- **The hook**, on all three: on the first boot with both offloading options on, "switched eth0 eth2 to
  brcm-prepend", accelerator in the path, traps to port 5. Hardware offloading off and a reboot: the regular tag
  on both conduits, no hook line, the accelerator not started. On again and a reboot: the prepended tag again.
- **Failsafe** (R6400 v1): the regular tag on both conduits, no accelerator, the network works; the normal boot
  after it switched to the prepended tag again.
- **TCP through the accelerator**, download / upload / both at once, Mbit/s, all `[HW_OFFLOAD]` at 0-10 % CPU:
  R6400 v1 IPv4 940 / 941 / 939 + 938, IPv6 926 / 928 / 926 + 925; EA6900 IPv4 941 / 941 / 939 + 937.
- **Moving ports** (R6400 v1 and EA6900): the same as with v3 below.
- **762, 2026-11-24** (b53 finds the FA by the chip id): the R6400 v2 (chip 53030, switch revision 0), where
  only the chip id finds it now, switched to the prepended tag at boot; TCP 941 / 941 / 939 + 938 Mbit/s through the
  FA at 95-100 % idle CPU. The EA6900 (switch rev 3) and R6400 v1 (rev 5) switched as before, the v1 at 940 / 941 /
  940 + 938. Without 762, a BCM47094 on an image for a BCM4708 board (an RT-AC66U B1 on the RT-AC68U image)
  kept the regular tag.

**R7000, 2026-11-26** (BCM4709, switch BCM53012 rev 5), these kit files with the b43-next kit, OpenWrt main
15df7fcd24: with both offloading options on and a reboot, "switched eth0 eth2 to brcm-prepend", accelerator in the
path, traps to port 5. TCP from a LAN PC through the FA: upload 941 Mbit/s, upload and download at once 938 + 892
(the WAN-side host, an MT6000, retransmitted as the sender, so 892 is its limit), `[HW_OFFLOAD]`, 0 % CPU, no
driver warnings. For comparison on the same router: about 550 Mbit/s each way in software, about 720 with
software offloading only.

The previous files of the same day (with 734 instead of the hook), built from the published kit files on another
build host and flashed on the EA6900: IPv4 939 / 941 / 939 + 938, IPv6 927 / 928 / 926 + 924, a 30-minute soak at
940 + 938 without a driver warning.

**Without hardware offloading**, in software: one direction 480-550 Mbit/s, but with download and upload at
once the download falls to almost nothing while the upload keeps about 500; one CPU is then fully busy with
softirq. The same with and without the hook, with the regular and with the prepended tag. With the accelerator
on this does not happen.

**#26789 v3 changes, 2026-11-23** (R6400 v2 and EA6900): moving a bridged LAN port to eth0 is refused with
`EBUSY`, the bridge's address keeps its static entry on port 8, and the LAN hosts keep reaching the router; the
WAN moves to eth0 and back during a TCP download, keeping its address from the device tree: 940 Mbit/s through the
FA, about 520-530 in software while on eth0, 937-941 after the move back. Nothing refused at boot.

**The previous kit, 2026-11-22** (the same FA code apart from the v3 changes above), built together with the
b43-next kit and flashed over the earlier images with the settings kept:

- **R6400 v2**, **R6400 v1** and **EA6900**: b53 chose the prepended tag by itself (734), accelerator in the path,
  traps to port 5, port 8 at 2 Gbit/s, the user ports on eth2, b43-next up.
- **10 x 50 s download and upload at once** (separate hosts on lan1 and lan4): R6400 v2 938-943 + 935-939,
  R6400 v1 940-943 + 938-939, EA6900 877-898 + 936-937 Mbit/s; all `[HW_OFFLOAD]` at 1-4 % CPU, no driver warnings.
- **PPPoE uplink** (R6400 v2, 760): the flows stay in software offload, `[OFFLOAD]`, with no accelerator entries;
  514 up / 550 down Mbit/s.

2026-11-21, #26789 with strrs's series on all three: TCP and UDP line rate with `[HW_OFFLOAD]`; FIN/RST close
connections in conntrack; the trap conduit down and up; VLAN filtering on and off; a static switch entry for the
next hop; hw-tc-offload off and on; a port leaving and rejoining the bridge; 2 x 128 connections at once; IPv6 at
928 / 928 Mbit/s; soaks of 28 and 30 minutes, then a reboot: no link drops, no driver warnings.

**Not tested:** a board without the accelerator, where b53 refuses the prepended tag and the hook keeps the
regular one. None of our routers is one.

## Sources

| Part | Author | Based on |
|---|---|---|
| `3-FA-1` | Erik Conijn; Semih Baskan (strrs) for 376, 379, 382, 750-759, the preinit hook and the checks in 703; Rosen Penev for 703 | register map and table formats from Broadcom's `et` driver (ISC license, router GPL source releases), b53's own register definitions, and measurements on the routers; see [northstar-fa/PROVENANCE.md](../northstar-fa/PROVENANCE.md) |
| `3-FA-2` | Erik Conijn | as above |
| `3-FA-4`, `3-FA-5`, `3-FA-7`, `diffconfig`, `apply.sh`, `gro-off.sh` | Erik Conijn | OpenWrt's own scripts and package configuration, measurements on the routers |

The only Broadcom-derived code is the flow accelerator driver (`bgmac-fa.c`, patch 723 and later), which keeps
Broadcom's copyright and ISC permission notice.
