#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko

echo "=== symbol ==="
sym=$("$CL/llvm-nm" "$KO" 2>/dev/null | awk '$3=="wiphy_register"{print $1; exit}')
echo "wiphy_register = 0x$sym"

start=$((0x$sym))
fault=$((start + 0x198))
stop=$((start + 0x1c0))
printf 'disassembling 0x%x .. 0x%x (fault at 0x%x)\n' "$start" "$stop" "$fault"

echo
echo "=== disassembly around the fault ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address="$start" --stop-address="$stop" "$KO" 2>/dev/null | sed -n '1,80p'
