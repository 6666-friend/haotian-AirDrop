#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== interface_modes |= NAN ==="
grep -n -B12 'interface_modes |= BIT(NL80211_IFTYPE_NAN)' "$Q/core/hdd/src/wlan_hdd_cfg80211.c" | head -25
echo
echo "=== nan_supported_bands ==="
grep -rn 'nan_supported_bands' "$Q/core/hdd/src/"*.c | cut -c1-150 | head -10
echo
echo "=== ops: start_nan / add_nan_func assignments ==="
grep -n 'start_nan\|stop_nan\|add_nan_func\|del_nan_func' "$Q/core/hdd/src/wlan_hdd_cfg80211.c" | head -20
