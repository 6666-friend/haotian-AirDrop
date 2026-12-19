#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
# wiphy_register @ 0x16a8, fault at +0x590 => 0x1c38
echo "=== around 0x1c20 - 0x1c60 ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x1c10 --stop-address=0x1c60 "$KO" 2>/dev/null | tail -25
echo
echo "=== all branches targeting 0x1c38 ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x16a8 --stop-address=0x1f40 "$KO" 2>/dev/null | grep -E '0x1c38 <' | sed 's/^/  /'
