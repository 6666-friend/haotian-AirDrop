#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
K=/mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko
echo "=== NAN callbacks present in our .ko? ==="
for s in wlan_hdd_cfg80211_start_nan wlan_hdd_cfg80211_stop_nan wlan_hdd_cfg80211_add_nan_func wlan_hdd_cfg80211_del_nan_func; do
  line=$("$CL/llvm-nm" "$K" 2>/dev/null | grep -E " ${s}\$" | head -1)
  printf '  %-36s %s\n' "$s" "${line:-MISSING}"
done
echo
echo "=== nan_supported_bands in our headers ==="
H="$HOME/build/gki-6.6.57/include/net/cfg80211.h"
grep -n 'nan_supported_bands\|u16 interface_modes\|interface_modes;' "$H" | head -5
echo
echo "=== our struct wiphy: offsets of the fields the device checks ==="
echo "(device reads interface_modes at 0x60, nan_supported_bands at 0x590)"
grep -n -B2 -A2 'nan_supported_bands' "$H" | head -12
