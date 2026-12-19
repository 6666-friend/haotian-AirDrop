#!/system/bin/sh
echo "=== uptime (alive?)"
cat /proc/uptime
echo
echo "=== modules"
lsmod | grep -E '^wonder|^qca_cld3'
echo
echo "=== interfaces"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== iw dev (wonder part)"
iw dev 2>/dev/null | grep -A6 -i wonder | head -20
echo
echo "=== link state"
ip -o link show wonder0 2>/dev/null | head -1
ip -o link show wondertap0 2>/dev/null | head -1
echo
echo "=== net/wonder sysctl"
ls /proc/sys/net/wonder 2>/dev/null
cat /proc/sys/net/wonder/wonder_enable 2>/dev/null || echo "(no sysctl)"
echo
echo "=== recent dmesg (wonder)"
dmesg | grep -aE 'wonder|wondertap' | tail -12
