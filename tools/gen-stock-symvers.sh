#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEV=/mnt/g/airdrop/artifacts/device
OUT="$HOME/build/stock-abi"
mkdir -p "$OUT"

export OBJCOPY="$CL/llvm-objcopy"

echo "=== toolchain check ==="
"$OBJCOPY" --version | head -1
python3 --version

echo
echo "=== extract __versions from stock wlan module ==="
python3 /mnt/g/airdrop/m1-stub/make-stock-abi.py \
  "$DEV/qca_cld3_peach_v2.ko" \
  -o "$OUT/stock-wlan.symvers" --stats 2>&1 | tail -8

echo
echo "=== also from cnss2 + cfg80211 (for cross-check / extra symbols) ==="
python3 /mnt/g/airdrop/m1-stub/make-stock-abi.py \
  "$DEV/cnss2.ko" "$DEV/cfg80211.ko" \
  -o "$OUT/stock-extra.symvers" --stats 2>&1 | tail -6

echo
echo "=== merged table ==="
cat "$OUT/stock-wlan.symvers" "$OUT/stock-extra.symvers" | sort -u > "$OUT/combined.symvers"
wc -l "$OUT/stock-wlan.symvers" "$OUT/stock-extra.symvers" "$OUT/combined.symvers"
echo
echo "=== sample ==="
head -5 "$OUT/combined.symvers"
echo "..."
grep -E 'get_hw_country_version|cfg80211_register_netdevice|cnss_register_driver' "$OUT/combined.symvers"
