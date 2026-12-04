#!/bin/sh
# apply.sh <openwrt tree>: apply this kit's patches in order and add its diffconfig to the tree's .config.
# Works from the kit folder (patches/, diffconfig) and from one flat folder with all kits, where this script
# is <n>-<Kit>-kit-apply.sh next to <n>-<Kit>-<m>-*.patch and <n>-<Kit>-kit-diffconfig.
# Needs OpenWrt main with Linux 6.18.66 (since 2026-12-03, commit b37e338a57): 080/081 are in that kernel, and 329
# and 383 change the EA6900 device tree.
# Then: ./scripts/feeds update -a && ./scripts/feeds install -a && make defconfig && make
set -e
T=${1:?usage: apply.sh <openwrt tree>}
K=$(cd "$(dirname "$0")" && pwd)
S=$(basename "$0")
case "$S" in
*-kit-apply.sh)
	P=${S%-kit-apply.sh}
	set -- "$K/$P"-[0-9]*.patch
	D="$K/$P-kit-diffconfig"
	;;
*)
	set -- "$K"/patches/*.patch
	D="$K/diffconfig"
	;;
esac
[ -e "$1" ] || { echo "no patches found next to $S" >&2; exit 1; }
[ -f "$D" ] || { echo "no diffconfig found: $D" >&2; exit 1; }
cd "$T"
for p in "$@"; do
	n=$(basename "$p")
	echo "applying $n"
	patch -p1 --forward --no-backup-if-mismatch < "$p"
done
touch .config
while IFS= read -r l; do
	grep -qxF "$l" .config || echo "$l" >> .config
done < "$D"
echo "done: now ./scripts/feeds update -a && ./scripts/feeds install -a && make defconfig && make -j\$(nproc)"
