#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
LOG="$HOME/build/logs/vmlinux-6118.log"
export PATH="$CL:$PATH"
export LOCALVERSION=
mkdir -p "$(dirname "$LOG")"

echo "=== rebuild vmlinux, full log -> $LOG ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 -j"$(nproc)" vmlinux >"$LOG" 2>&1
rc=$?
echo "rc=$rc"
echo
echo "=== errors ==="
grep -n -E 'error:|Error [0-9]|No rule|undefined' "$LOG" | head -40
echo
echo "=== tail ==="
tail -15 "$LOG"
