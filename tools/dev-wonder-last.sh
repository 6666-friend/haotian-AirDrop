#!/system/bin/sh
echo "=== uptime"
cat /proc/uptime
echo
echo "=== latest wonder-provider lines"
dmesg | grep -aE 'hdd_wondertap|wondertap0|Wonder RX channel|self peer' | tail -8
echo
echo "=== wlan0 still works"
iw dev wlan0 scan 2>&1 | head -2
