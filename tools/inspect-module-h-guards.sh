#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
H="$G/include/linux/module.h"
echo "=== guards around source_list / target_list / exit in include/linux/module.h ==="
grep -n -B4 -A2 'source_list\|target_list' "$H" | head -40
echo
echo "=== around the exit field ==="
grep -n -B8 -A4 'void (\*exit)(void)' "$H" | head -30
echo
echo "=== does .mod.c compile with CONFIG_MODULE_UNLOAD? check out-gki .config ==="
grep -E '^CONFIG_MODULE_UNLOAD' "$HOME/build/out-gki/.config" || echo "(not set)"
grep -E '^CONFIG_MODULE_UNLOAD' "$HOME/build/out-vmlinux/.config" || echo "(not set)"
