#!/system/bin/sh
# Live swap: unload the stock WLAN driver, load ours, verify, fall back on failure.
STOCK=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko
OURS=/data/local/tmp/q.ko
WONDER=/data/local/tmp/wonder.ko

echo "=== state before ==="
ls -la "$STOCK" "$OURS" 2>/dev/null
lsmod | grep -w qca_cld3_peach_v2
echo "interfaces:"
ip -o link show 2>/dev/null | awk -F': ' '{print "  " $2}' | head -10

echo
echo "=== rmmod stock ==="
rmmod qca_cld3_peach_v2
echo "rmmod rc=$?"
sleep 1
lsmod | grep -w qca_cld3_peach_v2 && echo "STILL LOADED" || echo "unloaded"

echo
echo "=== insmod ours ==="
insmod "$OURS"
rc=$?
echo "insmod rc=$rc"
sleep 4

echo
echo "=== after ==="
lsmod | grep -w qca_cld3_peach_v2 || echo "(our driver NOT loaded)"
echo "--- dmesg (last 25 lines mentioning wlan/cnss/qca) ---"
dmesg | grep -i -E 'qca_cld3|wlan|cnss|peach' | tail -25

echo
echo "=== fallback if needed ==="
if ! lsmod | grep -qw qca_cld3_peach_v2; then
  echo "our driver failed to stay loaded -> restoring stock"
  insmod "$STOCK"
  echo "stock insmod rc=$?"
  sleep 2
  lsmod | grep -w qca_cld3_peach_v2 || echo "STOCK RESTORE FAILED (reboot required)"
else
  echo "our driver is loaded; trying wonder"
  insmod "$WONDER"
  echo "wonder rc=$?"
  sleep 2
  lsmod | grep -w wonder || echo "(wonder not loaded)"
  dmesg | grep -i wonder | tail -10
fi
