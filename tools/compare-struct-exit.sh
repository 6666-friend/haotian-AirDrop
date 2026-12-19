#!/usr/bin/env bash
set -u
echo "=== struct module: exit/source_list/target_list offsets + size ==="
for v in "$HOME/build/out-vmlinux/vmlinux:pure gki_defconfig" \
         "$HOME/build/out-gki/vmlinux:gki + our fragments"; do
  path=${v%%:*}; label=${v##*:}
  echo "--- $label"
  if [ -f "$path" ]; then
    pahole -C module "$path" 2>/dev/null | grep -E 'source_list|target_list|exit\)|sizeof|size:|dyndbg_info|refcnt' | sed 's/^/    /'
    pahole -C module "$path" 2>/dev/null | tail -3 | sed 's/^/    /'
  else
    echo "    (no vmlinux)"
  fi
done
