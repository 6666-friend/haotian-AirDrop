#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
echo "=== wiphy_register 0x16a8 + 0x190 .. 0x1b0 (fault at +0x198 = 0x1840) ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x1830 --stop-address=0x1878 "$KO" 2>/dev/null | tail -20
echo
echo "=== also 0x1810-0x1848 for the branch into it ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x1808 --stop-address=0x1848 "$KO" 2>/dev/null | tail -20
