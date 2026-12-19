#!/system/bin/sh
echo "=== iw dev (wonder)"
iw dev 2>/dev/null | grep -A8 -i 'wonder' | head -30
echo
echo "=== wonder0 txpower"
iw dev wonder0 info 2>/dev/null | head -8
echo
echo "=== wonder sysctls"
ls /proc/sys/net/wonder 2>/dev/null
cat /proc/sys/net/wonder/* 2>/dev/null | head
