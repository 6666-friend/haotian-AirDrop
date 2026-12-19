#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
IMG=/mnt/g/airdrop/artifacts/device/boot_b.kernel.bin
OBJ="$HOME/build/stock-abi/device_kernel.o"

[ -f "$IMG" ] || { echo "no kernel image"; exit 1; }

if [ ! -f "$OBJ" ]; then
  echo "=== wrap raw Image as ELF for objdump ==="
  "$CL/llvm-objcopy" -I binary -O elf64-littleaarch64 "$IMG" "$OBJ" 2>&1 | head -3
fi
"$CL/llvm-readelf" -h "$OBJ" 2>/dev/null | head -6

echo
echo "=== sanity: bytes at 0x1808c0 (expect a function prologue) ==="
"$CL/llvm-objdump" -D --triple=aarch64 --start-address=0x1808c0 --stop-address=0x180900 "$OBJ" 2>/dev/null | tail -14

echo
echo "=== fault site: +0x2b0 .. +0x2d0 (0x180b70-0x180b90) ==="
"$CL/llvm-objdump" -D --triple=aarch64 --start-address=0x180b40 --stop-address=0x180bc0 "$OBJ" 2>/dev/null | tail -30
