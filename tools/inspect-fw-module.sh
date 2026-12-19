#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref || exit 1
echo "=== module/ tree"
find module -maxdepth 2 -type f | sort | head -30
echo
echo "=== customize.sh (install layout)"
head -60 module/customize.sh
echo
echo "=== how is fw_select built?"
grep -rn 'fw_select' --include=* . 2>/dev/null | grep -v '^Binary' | head -10
