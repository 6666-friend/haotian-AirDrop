#!/system/bin/sh
echo "=== find a stock module that is NOT loaded ==="
CAND="pps_core nfc nfc_core mtd mtd_blkdevs mtdblock ieee802154 mac802154 9pnet"
for m in $CAND; do
  if [ -f /vendor_dlkm/lib/modules/$m.ko ] && ! lsmod | grep -qw "$m"; then
    echo "candidate: $m"
    echo "--- insmod stock $m.ko"
    insmod /vendor_dlkm/lib/modules/$m.ko
    echo "rc=$?"
    sleep 1
    lsmod | grep -w "$m" || echo "(not loaded)"
    dmesg | tail -5
    exit 0
  fi
done
echo "no unloaded candidate found"
lsmod | head -5
