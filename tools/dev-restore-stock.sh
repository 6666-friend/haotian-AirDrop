#!/system/bin/sh
echo "=== unload ours ==="
rmmod qca_cld3_peach_v2 2>&1
sleep 1
echo "=== load stock ==="
insmod /vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko
echo "rc=$?"
sleep 5
echo "=== state ==="
lsmod | grep -w qca_cld3_peach_v2 || echo "(NOT loaded)"
ip -o link show 2>/dev/null | awk -F': ' '{print "  " $2}' | grep -i wlan || echo "  (no wlan ifaces)"
dmesg | grep -i -E 'wlan_hdd_cfg80211_register|wiphy register failed|Failed to probe' | tail -4
