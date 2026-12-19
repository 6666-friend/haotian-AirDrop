#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== build probe with -DCONFIG_DEBUG_INFO_BTF_MODULES ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" clean >/dev/null 2>&1 || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" \
  KCFLAGS="-DCONFIG_DEBUG_INFO_BTF_MODULES=1" modules 2>&1 | tail -6

KO="$HOME/build/probe-mod/airdrop_probe.ko"
"$CL/llvm-strip" --strip-debug "$KO" -o "$HOME/build/probe-mod/probe_fix.ko"
cp "$HOME/build/probe-mod/probe_fix.ko" /mnt/g/airdrop/artifacts/build/probe_fix.ko

echo
echo "=== relocation offset (expect exit at 0x5b8) ==="
"$CL/llvm-readelf" -r "$HOME/build/probe-mod/probe_fix.ko" 2>/dev/null | awk '/this_module/{f=1} f&&/R_AARCH64/{print "  " $0}' | head -6
modinfo "$HOME/build/probe-mod/probe_fix.ko" | grep -E 'vermagic|^name'
