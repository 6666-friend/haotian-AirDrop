#!/system/bin/sh
set -u
KO=/data/local/tmp/wonder.ko
echo "=== insmod ==="
insmod "$KO"
echo "rc=$?"
sleep 2
echo
echo "=== lsmod ==="
lsmod | grep -w wonder || echo "(not listed)"
echo
echo "=== sysfs ==="
ls /sys/module/wonder 2>/dev/null | head -10 || echo "(no sysfs)"
echo
echo "=== kernel log (module lines only) ==="
dmesg | grep -i -E 'wonder|Unknown symbol|disagrees' | tail -25
