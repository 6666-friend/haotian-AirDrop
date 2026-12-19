#!/system/bin/sh
ping -c 3 -W 2 -I xos0 fe80::d0bb:ccff:fe17:eee 2>&1 | tail -6
echo "rc=$?"
echo "=== counters"
for f in tx_packets rx_packets tx_bytes rx_bytes; do printf "%s=%s " "$f" "$(cat /sys/class/net/xos0/statistics/$f 2>/dev/null)"; done
echo
