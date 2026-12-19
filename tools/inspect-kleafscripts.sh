#!/usr/bin/env bash
set -u
P="$HOME/build/dada-pristine"
echo "=== bazel.WORKSPACE ==="
head -60 "$P/bazel.WORKSPACE" 2>/dev/null
echo
echo "=== build_with_bazel.py (head 40) ==="
head -40 "$P/build_with_bazel.py" 2>/dev/null
echo
echo "=== files referencing kleaf-scripts (top-level dirs) ==="
grep -rl 'kleaf-scripts' "$P" --include=*.bzl --include=BUILD.bazel --include=*.py --include=*.bazel 2>/dev/null | head -20
echo
echo "=== does setup.sh copy/provide kleaf-scripts? ==="
grep -n 'kleaf-scripts\|copy\|rsync\|cp -' "$HOME/build/miairdrop-ref/kernel/setup.sh" | head -30
echo
echo "=== does MiAirDrop tree dir have kleaf-scripts? ==="
find "$HOME/build/miairdrop-ref/kernel" -maxdepth 3 -name 'kleaf-scripts' 2>/dev/null | head
