#!/system/bin/sh
echo "=== ping the iPad AWDL link-local via xos0"
ping -6 -c 3 -W 2 -I xos0 fe80::d0bb:ccff:fe17:eee 2>&1 | tail -6
echo
echo "=== neigh"
ip -6 neigh show dev xos0 2>/dev/null
echo
echo "=== xos0 counters"
for f in tx_packets rx_packets; do printf "%s=%s " "$f" "$(cat /sys/class/net/xos0/statistics/$f 2>/dev/null)"; done
echo
echo "=== ifaces"
ls /sys/class/net | tr '\n' ' '
