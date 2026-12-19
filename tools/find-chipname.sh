#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== CHIP_NAME in Kbuild ==="
grep -n 'CHIP_NAME' "$Q/Kbuild" | head -20
echo
echo "=== context 5270-5295 ==="
sed -n '5270,5296p' "$Q/Kbuild"
