#!/system/bin/sh
echo "=== boot time"
uptime -s 2>/dev/null; date
echo
echo "=== any mishare/AirDrop logs today"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:|XosEngine' | tail -20
echo
echo "=== logcat buffer size"
logcat -g 2>/dev/null | head -8
