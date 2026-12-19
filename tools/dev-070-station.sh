#!/system/bin/sh
echo "=== dmesg around station add (00:13:35 -> now)"
dmesg | grep -aE 'wonder|Wonder|passthru|PASSTHRU|station' | tail -25
echo
echo "=== XosEngine stats / station"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -15
echo
echo "=== ip neigh / route"
ip -6 neigh show 2>/dev/null | head -5
ip -6 route 2>/dev/null | head -8
echo
echo "=== ifaces"
ls /sys/class/net | tr '\n' ' '
