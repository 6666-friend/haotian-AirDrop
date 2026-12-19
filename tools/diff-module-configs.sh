#!/usr/bin/env bash
set -u
echo "=== module-related / layout-affecting config diff ==="
diff <(grep -E '^CONFIG_MODULE|^# CONFIG_MODULE' "$HOME/build/out-vmlinux/.config" | sort) \
     <(grep -E '^CONFIG_MODULE|^# CONFIG_MODULE' "$HOME/build/out-gki/.config" | sort) || true
echo
echo "=== PLT / JUMP_LABEL / FTRACE / KALLSYMS / LTO / CFI ==="
for s in ARM64_MODULE_PLTS JUMP_LABEL DYNAMIC_FTRACE KALLSYMS LTO_NONE LTO_CLANG_THIN CFI_CLANG DEBUG_INFO DEBUG_INFO_BTF; do
  a=$(grep -E "^CONFIG_${s}=|^# CONFIG_${s} is not set" "$HOME/build/out-vmlinux/.config" | head -1)
  b=$(grep -E "^CONFIG_${s}=|^# CONFIG_${s} is not set" "$HOME/build/out-gki/.config" | head -1)
  [ "$a" = "$b" ] && printf '  %-22s same: %s\n' "$s" "$a" || printf '  %-22s DIFF\n     vmlinux: %s\n     gki    : %s\n' "$s" "$a" "$b"
done
