#!/usr/bin/env bash
set -u
for d in out-vmlinux out-gki; do
  echo "=== $d ==="
  A="$HOME/build/$d/include/generated/autoconf.h"
  if [ -f "$A" ]; then
    grep -E 'CONFIG_(MODULE_UNLOAD|ARM64_MODULE_PLTS|CFI_CLANG|MODULE_SIG_PROTECT|MODULE_STATS|KPROBES|KUNIT)\b' "$A" | head -12
    echo "  autoconf mtime: $(stat -c %y "$A" | cut -d. -f1)"
  else
    echo "  (no autoconf.h)"
  fi
  echo "  .config mtime : $(stat -c %y "$HOME/build/$d/.config" | cut -d. -f1)"
  echo
done

echo "=== .config values for those symbols ==="
for d in out-vmlinux out-gki; do
  echo "--- $d"
  grep -E '^CONFIG_(MODULE_UNLOAD|ARM64_MODULE_PLTS|CFI_CLANG|KPROBES|KUNIT)=' "$HOME/build/$d/.config" || echo "  (none set)"
done
