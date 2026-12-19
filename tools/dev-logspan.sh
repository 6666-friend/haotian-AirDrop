#!/system/bin/sh
echo "=== logcat time span (first/last timestamps)"
logcat -d -b all 2>/dev/null | head -3
logcat -d -b all 2>/dev/null | tail -3
echo
echo "=== any mishare/xos lines"
logcat -d -b all 2>/dev/null | grep -ac 'MiShare'
logcat -d -b all 2>/dev/null | grep -ac 'XosEngine'
