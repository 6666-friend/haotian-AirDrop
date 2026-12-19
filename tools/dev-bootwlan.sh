#!/system/bin/sh
echo "=== /sys/kernel/boot_wlan"
ls -la /sys/kernel/boot_wlan/ 2>&1
cat /sys/kernel/boot_wlan/boot_wlan 2>&1 | head -2
echo
echo "=== /dev/wlan"
ls -la /dev/wlan 2>&1
echo
echo "=== driver state class"
ls /sys/class/ 2>/dev/null | grep -i wlan
