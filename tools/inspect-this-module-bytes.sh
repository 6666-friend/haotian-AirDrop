#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
K=/mnt/g/airdrop/artifacts/build/probe57.ko

echo "=== bytes of .gnu.linkonce.this_module at 0x580..0x5c0 ==="
T=$(mktemp)
"$CL/llvm-objcopy" --dump-section .gnu.linkonce.this_module="$T" "$K" 2>/dev/null
sz=$(stat -c%s "$T")
echo "section size = $sz (0x$(printf %x "$sz"))"
dd if="$T" bs=1 skip=$((0x580)) count=$((0x40)) 2>/dev/null | od -An -tx1 -v | sed 's/^/  /'
rm -f "$T"

echo
echo "=== relocations into that section (target offsets) ==="
"$CL/llvm-readelf" -r "$K" 2>/dev/null | awk '/this_module/{f=1} f&&/R_AARCH64/{print "  " $0}' | head -10

echo
echo "=== does .mod.c in build dir show initializer? ==="
sed -n '1,60p' "$HOME/build/probe-mod/airdrop_probe.mod.c" 2>/dev/null | grep -n -A25 'this_module' | head -30
