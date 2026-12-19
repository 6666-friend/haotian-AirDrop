#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
VML="$HOME/build/out-6118/vmlinux"

[ -f "$VML" ] || { echo "no vmlinux"; exit 1; }

addr=$("$CL/llvm-nm" "$VML" 2>/dev/null | awk '$3=="mod_sysfs_setup"{print $1; exit}')
echo "mod_sysfs_setup @ 0x$addr"
[ -z "$addr" ] && exit 1

start=$((0x$addr + 0x280))
end=$((0x$addr + 0x2f0))
printf -v s '%x' "$start"
printf -v e '%x' "$end"

echo "=== disassembly around +0x280 .. +0x2f0 (fault at +0x2c0) ==="
"$CL/llvm-objdump" -d --no-show-raw-insn --start-address=0x$s --stop-address=0x$e "$VML" 2>/dev/null | tail -40
