#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-vmlinux"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

cd "$G"
echo "=== build all modules (vmlinux already done) ==="
make O="$OUT" ARCH=arm64 LLVM=1 -j"$(nproc)" modules 2>&1 | tail -15

echo
echo "=== Module.symvers ==="
ls -la "$OUT/Module.symvers" 2>/dev/null || echo "(missing)"
wc -l "$OUT/Module.symvers" 2>/dev/null || true
echo "--- mac80211 exports present?"
grep -c 'ieee80211_register_hw' "$OUT/Module.symvers" 2>/dev/null || true
ls -la "$OUT/net/mac80211/mac80211.ko" 2>/dev/null || true
