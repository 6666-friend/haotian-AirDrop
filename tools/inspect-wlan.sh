#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle"
echo "=== wlan-popsicle ==="
cd "$W" 2>/dev/null || { echo "NO wlan-popsicle"; exit 1; }
git log --oneline -1
git status --short | head -10
echo
echo "=== bzl file(s) ==="
find . -name 'wlan_qcacld3_modules.bzl' -o -name '*qcacld3*.bzl' 2>/dev/null
echo
echo "=== 'canoe' occurrences ==="
grep -rn 'canoe' --include=*.bzl . | head -30
echo
echo "=== 'sun' occurrences in bzl ==="
grep -rn '"sun"\|sun_perf\|peach-v2' --include=*.bzl . | head -30
echo
echo "=== BUILD.bazel targets mentioning sun ==="
grep -rn 'sun_' --include=BUILD.bazel . | head -20
echo
echo "=== soc-repo ==="
cd "$HOME/build/soc-repo" 2>/dev/null && { git log --oneline -1; ls -d drivers/misc/hwid drivers/power/supply/mca include/linux/mca 2>/dev/null; } || echo "NO soc-repo"
echo
echo "=== out-sun ==="
ls -la "$HOME/build/out-sun" 2>/dev/null | head -5
ls "$HOME/build/out-sun/.config" 2>/dev/null && grep -E 'CONFIG_LOCALVERSION|CONFIG_WERROR|CONFIG_CC_VERSION' "$HOME/build/out-sun/.config" 2>/dev/null | head -5
