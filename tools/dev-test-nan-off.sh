#!/system/bin/sh
STOCK=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko
OURS=/data/local/tmp/q.ko

echo "=== rmmod stock ==="
rmmod qca_cld3_peach_v2 2>&1
sleep 1
lsmod | grep -qw qca_cld3_peach_v2 && echo "still loaded" || echo "unloaded"

echo
echo "=== insmod ours ==="
insmod "$OURS"
echo "rc=$?"
sleep 6

echo
echo "=== state ==="
lsmod | grep -w qca_cld3_peach_v2 || echo "(NOT loaded)"
ip -o link show 2>/dev/null | awk -F': ' '{print "  " $2}' | grep -i wlan || echo "  (no wlan iface)"

echo
echo "=== dmesg ==="
dmesg | grep -i -E 'wiphy register|Failed to probe|WARNING:|wlan_hdd_cfg80211_register|wlan.*ready|hdd_wlan_startup' | tail -12

echo
echo "=== rollback if not loaded ==="
if ! lsmod | grep -qw qca_cld3_peach_v2; then
  echo "restoring stock"
  insmod "$STOCK"
  sleep 3
  lsmod | grep -qw qca_cld3_peach_v2 && echo "stock restored" || echo "STOCK RESTORE FAILED"
fi
