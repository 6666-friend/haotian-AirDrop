#!/usr/bin/env bash
set -u
K=/mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko
echo "=== wondertap strings in STOCK wlan driver ==="
strings -a "$K" 2>/dev/null | grep -i 'wondertap' | head -10
echo "count: $(strings -a "$K" 2>/dev/null | grep -ic wondertap)"
echo
echo "=== 'wonder' strings ==="
strings -a "$K" 2>/dev/null | grep -i 'wonder' | head -10
echo "count: $(strings -a "$K" 2>/dev/null | grep -ic wonder)"
echo
echo "=== passthrough / opmode strings ==="
strings -a "$K" 2>/dev/null | grep -i 'passthrough\|OPMODE_PASSTHROUGH' | head -5
echo
echo "=== exported symbols (ksymtab) containing wonder ==="
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
"$CL/llvm-nm" "$K" 2>/dev/null | grep -i 'wonder' | head -10
