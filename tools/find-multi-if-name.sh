#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== MULTI_IF_NAME in Kbuild ==="
grep -n 'MULTI_IF_NAME\|DYNAMIC_SINGLE_CHIP' "$Q/Kbuild" | head -20
echo
echo "=== last known compile flags for a file (shows what was defined) ==="
grep -o '\-DMULTI_IF_NAME=[^ ]*' "$Q"/.qca_cld3_peach_v2.mod.cmd 2>/dev/null | head -2
ls "$Q"/*.cmd 2>/dev/null | head
