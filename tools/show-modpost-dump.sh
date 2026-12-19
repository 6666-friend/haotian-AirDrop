#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
echo "=== read_dump() in modpost.c ==="
grep -n -A25 'read_dump' "$G/scripts/mod/modpost.c" | sed -n '1,60p' | cut -c1-140
