#!/usr/bin/env bash
set -u
P="$HOME/build/miairdrop-ref/kernel/patches/wlan.patch"
echo "=== patch lines containing wlan_op_mode_passthrough ==="
grep -n 'wlan_op_mode_passthrough' "$P" | cut -c1-150 | head -30
echo
echo "=== any ADDED enum member line? ==="
grep -n '^+\s*wlan_op_mode_passthrough' "$P" | head -10 || echo "(none added)"
echo
echo "=== current enum in cdp_txrx_cmn_struct.h ==="
sed -n '775,800p' "$HOME/build/wlan-popsicle/qca-wifi-host-cmn/dp/inc/cdp_txrx_cmn_struct.h" | cut -c1-120
echo
echo "=== is qcacld-3.0/cmn a symlink? ==="
ls -ld "$HOME/build/wlan-popsicle/qcacld-3.0/cmn"
