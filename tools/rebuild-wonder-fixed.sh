#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
WD="$HOME/build/wonder-6.6"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== rebuild wonder with BTF struct field ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$WD" clean >/dev/null 2>&1 || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$WD" CONFIG_ANDROID_WONDER=m \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules 2>&1 | tail -12

KO="$WD/wonder.ko"
[ -f "$KO" ] || { echo "NO wonder.ko"; exit 1; }
"$CL/llvm-strip" --strip-debug "$KO" -o "$HOME/build/ko-out/wonder.ko"
cp "$HOME/build/ko-out/wonder.ko" /mnt/g/airdrop/artifacts/build/wonder.ko

echo
echo "=== verify ==="
"$CL/llvm-readelf" -r "$HOME/build/ko-out/wonder.ko" 2>/dev/null | awk '/this_module/{f=1} f&&/R_AARCH64/{print "  " $0}' | head -6
modinfo "$HOME/build/ko-out/wonder.ko" | grep -E 'vermagic|^name|^depends'
ls -la /mnt/g/airdrop/artifacts/build/wonder.ko
