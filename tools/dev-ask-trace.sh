#!/system/bin/sh
echo "=== all pkt lines after Ask (15:48:53 - 15:49:10)"
logcat -d -b all 2>/dev/null | grep -aE 'pkt (rx|tx)' | awk '$1=="12-19" && $2>="15:48:53"' | head -40
echo "=== TX comp statuses during Ask"
dmesg | grep -a 'Wonder TX comp' | tail -20
echo "=== XosEngine stats"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -8
