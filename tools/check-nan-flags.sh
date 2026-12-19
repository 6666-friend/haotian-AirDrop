#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== compile flags actually used (from .cmd) ==="
for c in "$Q"/core/hdd/src/.wlan_hdd_cfg80211.o.cmd "$Q"/.qca_cld3_peach_v2.o.cmd; do
  [ -f "$c" ] || continue
  echo "--- $(basename "$c")"
  grep -o '\-DWLAN_FEATURE_NAN[^ ]*' "$c" | head -3 || echo "  (WLAN_FEATURE_NAN not defined)"
  grep -o '\-DWLAN_FEATURE_[A-Z0-9_]*' "$c" | sort -u | head -20
  break
done

echo
echo "=== does our built .ko contain the NAN callbacks? ==="
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
K=/mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko
"$CL/llvm-nm" "$K" 2>/dev/null | grep -i 'nan' | head -12
echo "count: $("$CL/llvm-nm" "$K" 2>/dev/null | grep -ic nan)"
