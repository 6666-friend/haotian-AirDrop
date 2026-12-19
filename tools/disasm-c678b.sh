#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
echo "=== 0x1950 - 0x1998 (the check that branches to 0x1c38) ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x1950 --stop-address=0x1998 "$KO" 2>/dev/null | tail -25
