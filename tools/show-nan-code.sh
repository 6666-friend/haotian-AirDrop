#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
F="$Q/core/hdd/src/wlan_hdd_cfg80211.c"
echo "=== 25614-25650 (set_nan_if_mode + supported_bands) ==="
sed -n '25614,25650p' "$F"
echo
echo "=== call sites (25950-25970) ==="
sed -n '25950,25970p' "$F"
echo
echo "=== guards around the ops (36240-36260) ==="
sed -n '36240,36260p' "$F"
echo
echo "=== guards around the nan functions (33170-33205) ==="
sed -n '33170,33205p' "$F"
