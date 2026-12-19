#!/system/bin/sh
echo "=== all MiShare: lines 00:06:37-39"
logcat -d -b all 2>/dev/null | grep -a 'MiShare:' | grep -aE '12-19 00:06:(3[7-9])' | head -40
echo
echo "=== TransActivity-related MiShare logs (any time)"
logcat -d -b all 2>/dev/null | grep -a 'MiShare:' | grep -aiE 'Trans|AirDrop mode|sendMode|trampoline|startTap' | tail -20
