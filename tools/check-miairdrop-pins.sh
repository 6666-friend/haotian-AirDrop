#!/usr/bin/env bash
set -u
echo "=== MiAirDrop pinned kernel/GKI versions ==="
cd "$HOME/build/miairdrop-ref" 2>/dev/null || exit 1
grep -rn -E '6\.6\.[0-9]+|android1[45]-[0-9]|KMI|kmi' \
  --include=*.sh --include=*.md --include=*.bzl --include=*.bazel --include=BUILD* --include=*.txt . 2>/dev/null \
  | grep -v '^\./\.git' | head -40
echo
echo "=== setup.sh head (if any) ==="
for f in $(find . -name 'setup.sh' -o -name '*.sh' | grep -v '\.git' | head -6); do echo "--- $f"; head -40 "$f"; done
echo
echo "=== superproject branches (googlesource) android15-6.6 ==="
timeout 90 git ls-remote --heads https://android.googlesource.com/kernel/superproject 2>&1 | grep -E 'android15-6\.6' | sort -k2 | head -40
