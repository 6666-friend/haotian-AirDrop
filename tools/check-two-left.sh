#!/usr/bin/env bash
set -u
echo "=== dev_set_mtu / debugfs_lookup_and_remove CRC in each source ==="
for f in \
  "$HOME/build/out-vmlinux/vmlinux.symvers:6.6.57 gki_defconfig" \
  "$HOME/build/out-6118/vmlinux.symvers:6.6.118 device config" \
  "$HOME/build/out-gki/Module.symvers:merged old" \
  "$HOME/build/stock-abi/combined-all.symvers:device modules"
do
  path=${f%%:*}; label=${f##*:}
  a=$(grep -P '\tdev_set_mtu\t' "$path" 2>/dev/null | awk '{print $1}' | head -1)
  b=$(grep -P '\tdebugfs_lookup_and_remove\t' "$path" 2>/dev/null | awk '{print $1}' | head -1)
  printf '%-28s dev_set_mtu=%-12s debugfs_lookup_and_remove=%s\n' "$label" "${a:-none}" "${b:-none}"
done

echo
echo "=== wonder usages ==="
grep -rn 'dev_set_mtu\|debugfs_lookup_and_remove' "$HOME/build/wonder-6.6"/*.c | cut -c1-160
