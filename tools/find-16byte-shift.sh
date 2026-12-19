#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"

echo "=== out-gki vmlinux present? ==="
ls -la "$HOME/build/out-gki/vmlinux" 2>/dev/null || echo "(none)"

if [ -f "$HOME/build/out-gki/vmlinux" ]; then
  addr=$("$CL/llvm-nm" "$HOME/build/out-gki/vmlinux" 2>/dev/null | awk '$3=="mod_sysfs_setup"{print $1; exit}')
  echo "mod_sysfs_setup=0x$addr"
  "$CL/llvm-objdump" -d --no-show-raw-insn "$HOME/build/out-gki/vmlinux" 2>/dev/null \
    | awk '/<mod_sysfs_setup>:/{inside=1} inside && /add\tx24, x19, #/{print; exit}'
fi

echo
echo "=== config diff: out-vmlinux (pure gki) vs out-gki (fragmented) ==="
diff <(grep -E '^CONFIG_' "$HOME/build/out-vmlinux/.config" | sort) \
     <(grep -E '^CONFIG_' "$HOME/build/out-gki/.config" | sort) \
  | grep -E '^[<>]' | head -40
