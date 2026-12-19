#!/system/bin/sh
echo "=== dmesg wonder/channel lines"
dmesg | grep -aiE 'wonder|channel' | tail -25
echo "=== XosEngine lines"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -15
echo "=== MiShare AirDrop lines"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:AirDrop' | tail -8
