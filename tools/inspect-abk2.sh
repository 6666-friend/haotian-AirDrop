#!/usr/bin/env bash
set -u
R="$HOME/build/abk-ref"
cd "$R" || exit 1
echo "=== scripts/ ==="
ls -la scripts | head -40
echo
echo "=== README: custom_external_module section ==="
sed -n '120,200p' README.md
echo
echo "=== workflows ==="
ls -la .github/workflows | head -30
