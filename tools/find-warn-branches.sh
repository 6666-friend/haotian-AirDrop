#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko

echo "=== all branches targeting 0x1840 (the WARN we hit) ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x16a8 --stop-address=0x1f40 "$KO" 2>/dev/null \
  | grep -E '0x1840 <' | sed 's/^/  /'

echo
echo "=== and what each source line is (context 20 instr before each) ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x17d0 --stop-address=0x1850 "$KO" 2>/dev/null | tail -50
