#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle"
echo "=== wlan_op_mode_passthrough occurrences ==="
grep -rn 'wlan_op_mode_passthrough' "$W" --include=*.h --include=*.c 2>/dev/null | cut -c1-170 | head -20
echo
echo "=== wlan_op_mode enum definition location ==="
grep -rn 'wlan_op_mode_ap\b' "$W" --include=*.h 2>/dev/null | cut -c1-140 | head -10
echo
echo "=== which tree does the bzl use as common? ==="
grep -n 'WLAN_COMMON_ROOT\|qca-wifi-host-cmn' "$W/qcacld-3.0/wlan_qcacld3_modules.bzl" 2>/dev/null | cut -c1-160 | head -10
echo
echo "=== top-level dirs of wlan-popsicle ==="
ls -d "$W"/*/ | head -20
