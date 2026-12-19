#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
STOCK=/mnt/g/airdrop/artifacts/device/stko/cnss2.ko
OURS="$HOME/build/probe-mod/probe6118.ko"

secs() { "$CL/llvm-readelf" -SW "$1" 2>/dev/null | awk '/^\s*\[/ {print $2, $3, $8}' | sed 's/^\.//'; }

echo "=== sections only in STOCK (cnss2.ko) ==="
comm -23 <(secs "$STOCK" | sort -u) <(secs "$OURS" | sort -u) | head -20
echo
echo "=== sections only in OURS (probe) ==="
comm -13 <(secs "$STOCK" | sort -u) <(secs "$OURS" | sort -u) | head -20
echo
echo "=== ours: full section list ==="
"$CL/llvm-readelf" -SW "$OURS" 2>/dev/null | awk '/^\s*\[/ {printf "%-34s %-10s %s\n", $2, $3, $6}' | head -40
echo
echo "=== build-id note present? ==="
"$CL/llvm-readelf" -n "$STOCK" 2>/dev/null | head -4
echo "--- ours:"
"$CL/llvm-readelf" -n "$OURS" 2>/dev/null | head -4
