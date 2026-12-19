#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO=/mnt/g/airdrop/artifacts/device/stko/mac80211.ko

echo "=== do __crc_* symbols carry values? ==="
"$CL/llvm-nm" "$KO" 2>/dev/null | grep '__crc_' | head -10
echo "count: $("$CL/llvm-nm" "$KO" 2>/dev/null | grep -c '__crc_')"

echo
echo "=== look for our 18 missing mac80211 symbols ==="
for s in ieee80211_register_hw get_wiphy_regdom ieee80211_tx_dequeue wiphy_to_ieee80211_hw; do
  line=$("$CL/llvm-nm" "$KO" 2>/dev/null | grep -E " __crc_${s}\$" | head -1)
  printf '%-32s %s\n' "$s" "${line:-MISSING}"
done

echo
echo "=== sections named kcrctab ==="
"$CL/llvm-readelf" -S "$KO" 2>/dev/null | grep -i 'kcrctab' | head -5
