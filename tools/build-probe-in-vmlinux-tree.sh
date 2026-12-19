#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-vmlinux"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== out-vmlinux config sanity ==="
grep -E '^CONFIG_MODULE_UNLOAD|^CONFIG_ARM64_MODULE_PLTS|^CONFIG_CFI_CLANG|^CONFIG_DYNAMIC_FTRACE' "$OUT/.config" || true

echo
echo "=== build probe against out-vmlinux ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" clean >/dev/null 2>&1 || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" modules 2>&1 | tail -6

KO="$HOME/build/probe-mod/airdrop_probe.ko"
"$CL/llvm-strip" --strip-debug "$KO" -o "$HOME/build/probe-mod/probe_gki.ko"

echo
echo "=== relocation offsets (expect exit at 0x5b8 to match the device) ==="
"$CL/llvm-readelf" -r "$HOME/build/probe-mod/probe_gki.ko" 2>/dev/null | awk '/this_module/{f=1} f&&/R_AARCH64/{print "  " $0}' | head -6

cp "$HOME/build/probe-mod/probe_gki.ko" /mnt/g/airdrop/artifacts/build/probe_gki.ko
modinfo "$HOME/build/probe-mod/probe_gki.ko" | grep -E 'vermagic|^name'
