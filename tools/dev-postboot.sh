#!/system/bin/sh
echo "=== uptime"
cat /proc/uptime
echo
echo "=== firmware_class.path"
cat /sys/module/firmware_class/parameters/path 2>/dev/null
echo
echo "=== module dirs"
ls /data/adb/modules 2>/dev/null | grep -i haotian
ls /data/adb/modules_update 2>/dev/null | grep -i haotian
echo
echo "=== our logs"
dmesg | grep -a "haotian_peach_fw" | tail -10
echo
echo "=== state markers"
ls -la /metadata/haotian_peach_fw 2>/dev/null || echo "(no state dir)"
echo
echo "=== disable flag"
ls /data/adb/modules/haotian_peach_fw/disable 2>/dev/null && echo "DISABLED" || echo "(enabled)"
echo
echo "=== wlan0 / scan"
ip -o link show wlan0 2>/dev/null | head -2
iw dev wlan0 scan 2>&1 | head -3
