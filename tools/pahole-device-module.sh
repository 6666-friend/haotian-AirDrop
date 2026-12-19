#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
BTF=/mnt/g/airdrop/artifacts/device/vmlinux.btf
BASE="$HOME/build/probe-mod/probe57.ko"
OUT="$HOME/build/stock-abi/btfcarrier.o"

ls -la "$BTF" 2>/dev/null || { echo "BTF not pulled"; exit 1; }

echo "=== wrap raw BTF into an ELF so pahole can read it ==="
cp "$BASE" "$OUT"
"$CL/llvm-objcopy" --add-section .BTF="$BTF" "$OUT" 2>&1 | head -3
"$CL/llvm-readelf" -SW "$OUT" 2>/dev/null | grep -i '\.BTF' | head -3

echo
echo "=== device kernel: struct module ==="
pahole -C module "$OUT" 2>&1 | head -55
