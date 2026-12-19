#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
S="$HOME/build/superproject"

echo "=== LOCALVERSION / KMI in GKI build configs ==="
ls "$G" | grep -i -E 'build\.config|\.bazelrc' | head -20
echo "--- grep:"
grep -rn 'LOCALVERSION\|KMI_GENERATION\|android15-' "$G"/build.config* 2>/dev/null | head -20
echo
echo "=== 4k vs 16k variants ==="
ls "$G"/build.config.gki* 2>/dev/null
echo
echo "=== clang prebuilt ==="
ls "$S/prebuilts/clang/host/linux-x86/" 2>/dev/null | head
CL=$(ls -d "$S"/prebuilts/clang/host/linux-x86/*/bin 2>/dev/null | head -1)
echo "clang bin dir: $CL"
[ -n "${CL:-}" ] && "$CL/clang" --version 2>&1 | head -2
echo
echo "=== build-tools / other prebuilts present ==="
ls "$S/prebuilts/" 2>/dev/null | head -20
