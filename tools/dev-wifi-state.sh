#!/system/bin/sh
echo "=== uptime"
cat /proc/uptime
echo
echo "=== /sys/class/ieee80211"
ls -d /sys/class/ieee80211/* 2>/dev/null || echo "  (no phy => wiphy never registered)"
echo
echo "=== wiphy register / startup lines (last 8)"
dmesg | grep -E 'wiphy register|Failed to probe host|cfg80211_register|Failed to initialize wiphy' | tail -8
echo
echo "=== last 25 wifi-ish lines regardless of age"
dmesg | grep -iE 'peach_v2|cfg80211|wlan_hdd' | tail -25
