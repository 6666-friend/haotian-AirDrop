#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine|MiShare:AirDrop' | tail -25
echo
echo "=== xos0 stats"
for f in tx_packets rx_packets tx_bytes rx_bytes; do printf "%s=%s " "$f" "$(cat /sys/class/net/xos0/statistics/$f 2>/dev/null)"; done
echo
echo "=== host tcp6 link-local sockets"
grep -a -c 'FE80' /proc/net/tcp6 2>/dev/null
grep -a 'FE80\|fe80' /proc/net/tcp6 2>/dev/null | head -5
