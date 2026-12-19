#!/system/bin/sh
echo "=== all occurrences of driver state control param"
logcat -d -b all 2>/dev/null | grep -a 'driver state control' | head -10
echo
echo "=== all occurrences of 'Failed to load WiFi driver'"
logcat -d -b all 2>/dev/null | grep -a 'Failed to load WiFi driver' | head -10
echo
echo "=== cnss2 / other module params with state"
ls /sys/module/cnss2/parameters 2>/dev/null
ls /sys/module/*/parameters/* 2>/dev/null | grep -iE 'state|driver' | head -20
echo
echo "=== /sys/class/net/wlan0 entries"
ls /sys/class/net/wlan0/ 2>/dev/null | head -20
