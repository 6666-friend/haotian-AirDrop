#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"

check() { # $1 = vmlinux path, $2 = label
  local vml=$1 label=$2
  [ -f "$vml" ] || { echo "$label: no vmlinux"; return; }
  local addr
  addr=$("$CL/llvm-nm" "$vml" 2>/dev/null | awk '$3=="mod_sysfs_setup"{print $1; exit}')
  [ -z "${addr:-}" ] && { echo "$label: symbol not found"; return; }
  local off
  off=$("$CL/llvm-objdump" -d --no-show-raw-insn "$vml" 2>/dev/null \
        | awk -v start="<mod_sysfs_setup>:" '
            $0 ~ start {inside=1}
            inside && /add\tx24, x19, #/ {print; exit}')
  printf '%-24s mod_sysfs_setup=0x%s  %s\n' "$label" "$addr" "${off:-not-found}"
}

echo "=== our builds: which source_list offset does each compute? ==="
check "$HOME/build/out-vmlinux/vmlinux" "6.6.57 clean"
check "$HOME/build/out-6118/vmlinux"    "6.6.118 device-config"

echo
echo "=== device (from boot_b Image): add x24, x19, #0x5a8 ==="
