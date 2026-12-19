#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
echo "=== main.c around the SIG_PROTECT ifdef (2080-2110) ==="
sed -n '2075,2115p' "$G/kernel/module/main.c" | cut -c1-130
echo
echo "=== signing.c ifdefs ==="
sed -n '18,40p' "$G/kernel/module/signing.c" | cut -c1-130
echo "..."
sed -n '125,150p' "$G/kernel/module/signing.c" | cut -c1-130
