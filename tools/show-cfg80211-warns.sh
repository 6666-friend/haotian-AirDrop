#!/usr/bin/env bash
set -u
C="$HOME/build/gki-6.6.57/net/wireless/core.c"
echo "=== core.c around 455-470 ==="
sed -n '450,472p' "$C"
echo
echo "=== core.c around 710-730 ==="
sed -n '705,735p' "$C"
