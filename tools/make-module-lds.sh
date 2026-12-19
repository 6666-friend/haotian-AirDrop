#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== target line 1510-1520 of top Makefile (context) ==="
sed -n '1508,1520p' "$G/Makefile"

echo
echo "=== make scripts/module.lds ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 scripts/module.lds 2>&1 | tail -8
ls -la "$OUT/scripts/module.lds" 2>/dev/null || echo "STILL MISSING"
