#!/system/bin/sh
echo "=== full dmesg context for the two WARNs ==="
dmesg | grep -n -B12 'hdd_cfg80211_wiphy_alloc+0x3c' | head -40
echo
echo "-----"
echo
dmesg | grep -n -B12 'wlan_hdd_cfg80211_register+0x38' | head -40
echo
echo "=== wiphy register failure line with context ==="
dmesg | grep -n -B6 -A3 'wiphy register failed' | head -30
