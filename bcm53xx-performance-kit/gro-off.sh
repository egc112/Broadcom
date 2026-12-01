#!/bin/sh
# gro-off.sh: switch GRO off on the switch ports of a Northstar router (bcm53xx) for faster software flow offloading.
# Not built in: copy it to the router (e.g. /etc/gro-off.sh), install ethtool, and call it from /etc/rc.local
# (LuCI: System > Startup > Local Startup), above the 'exit 0':  sh /etc/gro-off.sh  (or: sh /etc/gro-off.sh lan)
# Why and the drawbacks: README.md, "GRO off for software flow offloading".
#
#   gro-off.sh          GRO off on the WAN switch port: faster downloads
#   gro-off.sh lan      also on the LAN switch ports: faster uploads too, but slower TCP from the LAN to the
#                       router itself (a USB disk, LuCI uploads)
#   gro-off.sh on       GRO back on, on all switch ports
#   gro-off.sh status   show GRO per switch port and the flow offloading setting
#   add 'force' to switch GRO off without software flow offloading (it then makes forwarding slower)
#
# Runs only with software flow offloading on, which hardware offloading (the FA) needs as well: with the FA,
# connections it cannot take (PPPoE) run in the software flowtable, and those gain too.
#
# The setting is lost at reboot; rc.local sets it again at every boot.

log() { echo "gro-off: $*"; logger -t gro-off "$*"; }

command -v ethtool >/dev/null || { log "ethtool not installed (apk add ethtool / opkg install ethtool)"; exit 1; }

# The switch's user ports: interfaces whose lower device (iflink) is a DSA conduit.
ports=
for c in /sys/class/net/*; do
	[ -d "$c/dsa" ] || continue
	ci=$(cat "$c/ifindex")
	for l in /sys/class/net/*/iflink; do
		d=${l%/iflink}
		[ "$d" = "$c" ] && continue
		[ "$(cat "$l")" = "$ci" ] && [ "$(cat "$d/ifindex")" != "$ci" ] && ports="$ports ${d##*/}"
	done
done
[ -n "$ports" ] || { log "no switch (DSA) ports found"; exit 1; }

# The WAN's switch port: the device of the 'wan' interface, without a VLAN suffix (wan.7 -> wan).
# PPPoE runs on that device too, so the same port.
wan=$(uci -q get network.wan.device || uci -q get network.wan.ifname)
wan=${wan%%.*}
case " $ports " in
*" $wan "*) ;;
*) [ -d /sys/class/net/wan ] && wan=wan || wan= ;;
esac

state() { ethtool -k "$1" 2>/dev/null | sed -n 's/^generic-receive-offload: //p'; }

case "$1" in
status)
	echo "flow offloading: software $(uci -q get firewall.@defaults[0].flow_offloading || echo 0)," \
		"hardware $(uci -q get firewall.@defaults[0].flow_offloading_hw || echo 0)"
	for p in $ports; do echo "$p: GRO $(state "$p")$([ "$p" = "$wan" ] && echo ' (WAN)')"; done
	exit 0
	;;
on)
	for p in $ports; do ethtool -K "$p" gro on 2>/dev/null; done
	log "GRO on:$ports"
	exit 0
	;;
""|lan|force|"lan force"|"force lan") ;;
*) echo "usage: $0 [lan] [force] | on | status" >&2; exit 2 ;;
esac

lan=0; force=0
for a in "$@"; do case "$a" in lan) lan=1 ;; force) force=1 ;; esac; done

# flow_offloading=1 is software offloading; hardware offloading (flow_offloading_hw=1) comes on top of it
if [ "$(uci -q get firewall.@defaults[0].flow_offloading)" != 1 ] && [ $force = 0 ]; then
	log "flow offloading (software, also needed for hardware) is off: GRO stays on (without offloading GRO off is slower; 'force' overrides)"
	exit 0
fi

[ -n "$wan" ] || { log "WAN switch port not found"; exit 1; }
off=$wan
if [ $lan = 1 ]; then
	for p in $ports; do [ "$p" != "$wan" ] && off="$off $p"; done
fi
for p in $off; do ethtool -K "$p" gro off 2>/dev/null || log "$p: ethtool failed"; done
log "GRO off: $off"
