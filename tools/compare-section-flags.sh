#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
show() { # $1 ko, $2 label
  echo "=== $2 ==="
  "$CL/llvm-readelf" -SW "$1" 2>/dev/null | awk '
    /\.gnu\.linkonce\.this_module|\.modinfo|\.text |\.data |\.bss / {
      printf "  %-34s %-9s %-8s %s\n", $2, $3, $6, $7
    }'
  echo "  --- full section order (first 20):"
  "$CL/llvm-readelf" -SW "$1" 2>/dev/null | awk '/^\s*\[/ {printf "     %s\n", $2}' | head -20
}

show /mnt/g/airdrop/artifacts/device/stko/cnss2.ko "stock cnss2.ko"
echo
show /mnt/g/airdrop/artifacts/build/probe57.ko "our probe57.ko"
