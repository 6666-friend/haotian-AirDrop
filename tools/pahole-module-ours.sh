#!/usr/bin/env bash
set -u
BTF="$HOME/build/stock-abi/vmlinux.btf.dump"
echo "=== pahole on our 6.6.57 vmlinux (has BTF) ==="
if [ -f "$HOME/build/out-vmlinux/vmlinux" ]; then
  pahole -C module "$HOME/build/out-vmlinux/vmlinux" 2>/dev/null | head -60
else
  echo "(no out-vmlinux/vmlinux)"
fi
