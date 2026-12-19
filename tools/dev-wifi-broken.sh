#!/system/bin/sh
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)"
echo
echo "=== wifi settings"
echo "wifi_on=$(settings get global wifi_on)"
echo "=== wlan state"
ip -o link show wlan0 2>&1 | head -2
ip -o addr show wlan0 2>&1 | head -3
echo "=== modules"
lsmod | grep -E '^wonder|^qca_cld3|^cfg80211'
echo
echo "=== sysfs wlan"
cat /sys/module/qca_cld3_peach_v2/initstate 2>/dev/null
echo "=== iw dev"
iw dev 2>&1 | head -30
echo
echo "=== interfaces"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== scan test"
iw dev wlan0 scan 2>&1 | head -4
echo
echo "=== recent wifi errors in dmesg"
dmesg | grep -aiE 'qca_cld3|peach_v2' | tail -15
