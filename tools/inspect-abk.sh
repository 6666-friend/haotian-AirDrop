#!/usr/bin/env bash
set -u
R="$HOME/build/abk-ref"
cd "$R" || exit 1
echo "=== KERNEL_VERSION_SUPPORT.md ==="
cat KERNEL_VERSION_SUPPORT.md
echo
echo "=== ddk/ tree ==="
find ddk -maxdepth 3 | head -60
echo
echo "=== README: DDK sections ==="
grep -n -i -A6 'ddk' README.md | head -80
