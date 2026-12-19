#!/usr/bin/env bash
set -u
echo "=== search wlan tree ==="
grep -rn 'cnss_set_vendor_wonder_priv_data' "$HOME/build/wlan-popsicle" 2>/dev/null | cut -c1-170 | head -10
echo
echo "=== search miairdrop-ref (incl. patches) ==="
grep -rn 'cnss_set_vendor_wonder_priv_data' "$HOME/build/miairdrop-ref" 2>/dev/null | cut -c1-170 | head -10
echo
echo "=== search abk-ref ==="
grep -rn 'cnss_set_vendor_wonder_priv_data' "$HOME/build/abk-ref" 2>/dev/null | cut -c1-170 | head -5
echo
echo "=== context in wlan_hdd_wondertap.c around the call ==="
F="$HOME/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c"
sed -n '1575,1600p' "$F" | cut -c1-140
echo "..."
sed -n '1640,1700p' "$F" | cut -c1-140
