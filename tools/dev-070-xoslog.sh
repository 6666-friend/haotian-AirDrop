#!/system/bin/sh
echo "=== XosEngine 00:13:34-00:13:40"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:13:(3[4-9]|40)' | grep -a 'XosEngine' | head -30
echo
echo "=== xos0 statistics"
for f in tx_packets tx_bytes rx_packets rx_bytes tx_errors rx_errors tx_dropped rx_dropped; do
	printf "%s=%s " "$f" "$(cat /sys/class/net/xos0/statistics/$f 2>/dev/null)"
done
echo
cat /proc/net/tcp6 2>/dev/null | awk 'NR==1 || $4=="03" || $4=="01"' | head -8
