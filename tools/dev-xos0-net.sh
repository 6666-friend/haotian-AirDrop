#!/system/bin/sh
echo "=== xos0 addresses/routes"
ip -o addr show dev xos0 2>/dev/null
ip -6 route 2>/dev/null | head -10
ip -6 neigh 2>/dev/null | head -10
echo
echo "=== dmesg wonder TX/RX (recent)"
dmesg | grep -aiE 'wonder|wondertap' | tail -20
echo
echo "=== XosEngine recent"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -20
