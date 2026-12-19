#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEV=/mnt/g/airdrop/artifacts/device/stko
OUT="$HOME/build/stock-abi"
export READELF="$CL/llvm-readelf"
export OBJCOPY="$CL/llvm-objcopy"

python3 /mnt/g/airdrop/m1-stub/extract-export-crc.py \
  "$DEV/mac80211.ko" "$DEV/cfg80211.ko" "$DEV/cnss2.ko" "$DEV/ipam.ko" \
  -o "$OUT/device-exports.symvers" 2>&1 | tail -8

echo
wc -l "$OUT/device-exports.symvers"
echo "=== spot checks ==="
for s in ieee80211_register_hw get_wiphy_regdom cfg80211_register_netdevice cnss_register_driver; do
  grep -P "\t${s}\t" "$OUT/device-exports.symvers" | head -1 || echo "$s MISSING"
done
