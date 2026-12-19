#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== PREFIX definition ==="
grep -rn 'define PREFIX' "$Q" --include=*.h --include=*.c 2>/dev/null | cut -c1-160 | head -10
echo
echo "=== context in wlan_hdd_misc.h ==="
sed -n '35,55p' "$Q/core/hdd/inc/wlan_hdd_misc.h"
echo
echo "=== Kbuild: what defines PREFIX? ==="
grep -n 'PREFIX' "$Q/Kbuild" | head -10
