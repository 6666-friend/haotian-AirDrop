#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

cd "$G" || exit 1
echo "=== before ==="
cat "$OUT/include/config/kernel.release" 2>/dev/null
grep -h 'UTS_RELEASE' "$OUT/include/generated/utsrelease.h" 2>/dev/null

rm -f "$OUT/include/config/kernel.release" "$OUT/include/generated/utsrelease.h" "$OUT/include/generated/compile.h"

echo "=== regenerate ==="
make -s O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -10

echo "=== after ==="
REL=$(cat "$OUT/include/config/kernel.release" 2>/dev/null)
echo "kernel.release = [$REL]"
grep -h 'UTS_RELEASE' "$OUT/include/generated/utsrelease.h" 2>/dev/null

if [ "$REL" = "6.6.57-android15-8-4k" ]; then
  echo "OK: exact"
else
  echo "!! mismatch"
fi
