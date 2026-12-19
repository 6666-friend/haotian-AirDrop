#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
dump() { # $1 ko  $2 label
  local t; t=$(mktemp)
  "$CL/llvm-objcopy" --dump-section .gnu.linkonce.this_module="$t" "$1" 2>/dev/null
  local sz; sz=$(stat -c%s "$t" 2>/dev/null || echo 0)
  printf '%-24s size=%-6s bytes[0x590..0x5c0]: ' "$2" "$sz"
  if [ "$sz" -gt 0 ]; then
    dd if="$t" bs=1 skip=$((0x590)) count=$((0x30)) 2>/dev/null | od -An -tx1 | tr -d '\n'
  fi
  echo
  rm -f "$t"
}

dump /mnt/g/airdrop/artifacts/device/stko/cnss2.ko "stock cnss2"
dump /mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko "stock qca_cld3"
dump "$HOME/build/probe-mod/probe57.ko" "our probe57"
dump "$HOME/build/probe-mod/probe6118.ko" "our probe6118"

echo
echo "=== whole section first 0x60 bytes (name offset 24 = 0x18) ==="
for f in /mnt/g/airdrop/artifacts/device/stko/cnss2.ko "$HOME/build/probe-mod/probe57.ko"; do
  t=$(mktemp); "$CL/llvm-objcopy" --dump-section .gnu.linkonce.this_module="$t" "$f" 2>/dev/null
  echo "--- $(basename "$f")"
  od -An -tx1 -N 96 "$t" | head -6
  rm -f "$t"
done
