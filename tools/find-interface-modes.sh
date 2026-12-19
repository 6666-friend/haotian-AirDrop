#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== interface_modes assignments ==="
grep -rn 'interface_modes' "$Q" --include=*.c 2>/dev/null | cut -c1-170 | head -20
echo
echo "=== context around the assignment ==="
f=$(grep -rl 'interface_modes =' "$Q" --include=*.c 2>/dev/null | head -1)
echo "file: $f"
[ -n "${f:-}" ] && grep -n -B10 -A20 'interface_modes =' "$f" | head -50
