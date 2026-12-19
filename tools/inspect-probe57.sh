#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
for f in "$HOME/build/probe-mod/probe57.ko" "$HOME/build/probe-mod/probe6118.ko" \
         "$HOME/build/probe-mod/airdrop_probe.ko" /mnt/g/airdrop/artifacts/build/probe57.ko; do
  echo "=== $f ==="
  ls -la "$f" 2>/dev/null | awk '{print "  size:", $5}'
  "$CL/llvm-readelf" -SW "$f" 2>/dev/null | awk '/^\s*\[/ {printf "  %-32s %s\n", $2, $6}' | grep -E 'this_module|versions|modinfo|symtab|text' | head -8
  echo
done
