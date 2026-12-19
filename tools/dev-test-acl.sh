#!/system/bin/sh
STOCK=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko
OURS=/data/local/tmp/q.ko

rmmod qca_cld3_peach_v2 2>/dev/null
sleep 1
echo "=== insmod ours ==="
insmod "$OURS"
echo "rc=$?"
sleep 7

echo
echo "=== wlan interfaces ==="
IFS=$(ip -o link show 2>/dev/null | awk -F': ' '{print $2}' | grep -i wlan | tr '\n' ' ')
echo "  ifaces: ${IFS:-none}"

echo
echo "=== dmesg ==="
dmesg | grep -i -E 'wiphy register|Failed to probe|WARNING:.*wiphy|wlan.*ready|hdd_wlan_startup|hdd_cfg80211_register' | tail -10

if [ -z "$IFS" ]; then
  echo
  echo "=== no wlan iface -> rollback to stock ==="
  rmmod qca_cld3_peach_v2 2>/dev/null
  sleep 1
  insmod "$STOCK"
  sleep 5
  ip -o link show 2>/dev/null | awk -F': ' '{print "  " $2}' | grep -i wlan || echo "  STOCK ALSO NO IFACE"
else
  echo
  echo "=== driver registered a wlan interface ==="
fi
