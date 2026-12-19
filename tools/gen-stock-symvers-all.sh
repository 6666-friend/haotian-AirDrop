#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEV=/mnt/g/airdrop/artifacts/device/stko
OUT="$HOME/build/stock-abi"
mkdir -p "$OUT"
export OBJCOPY="$CL/llvm-objcopy"

echo "=== modules in scope: $(ls "$DEV"/*.ko | wc -l) ==="
python3 /mnt/g/airdrop/m1-stub/make-stock-abi.py "$DEV"/*.ko \
  -o "$OUT/combined.symvers" --stats 2>&1 | tail -30

echo
echo "=== table size ==="
wc -l "$OUT/combined.symvers"
echo "=== coverage check for the previously missing symbols ==="
for s in wireless_send_event netdev_core_stats_alloc dev_open capable __dynamic_pr_debug strrchr kmem_cache_create kmem_cache_free kmem_cache_destroy; do
  line=$(grep -P "\t${s}\t" "$OUT/combined.symvers" | head -1)
  printf '%-28s %s\n' "$s" "${line:-MISSING}"
done
