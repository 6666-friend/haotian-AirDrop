#!/system/bin/sh
echo "=== active slot ==="
getprop ro.boot.slot_suffix
getprop ro.boot.slot
echo
echo "=== first 32 bytes (hex) of candidate partitions ==="
for p in boot_a boot_b init_boot_a init_boot_b vendor_boot_a vendor_boot_b; do
  d=/dev/block/by-name/$p
  [ -e "$d" ] || { echo "$p: missing"; continue; }
  printf '%-16s ' "$p"
  dd if="$d" bs=32 count=1 2>/dev/null | od -An -tx1 | tr -d '\n'
  echo
done
echo
echo "=== sizes ==="
for p in boot_a boot_b vendor_boot_a; do
  d=/dev/block/by-name/$p
  [ -e "$d" ] && { printf '%-16s ' "$p"; blockdev --getsize64 "$d" 2>/dev/null || echo '?'; }
done
