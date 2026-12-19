#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
echo "=== where Makefile.modfinal is included ==="
grep -n 'Makefile.modfinal\|__modfinal\|modfinal' "$G/Makefile" | head -20
echo
echo "=== %.ko rule in Makefile.modfinal ==="
grep -n -B3 -A12 '%.ko' "$G/scripts/Makefile.modfinal" | head -40
echo
echo "=== compare with the 6.6.57 tree ==="
echo "--- 6.6.57:"
grep -n '__modfinal\|Makefile.modfinal' "$HOME/build/gki-6.6.57/Makefile" | head -10
echo "--- 6.6.57 Makefile.modfinal %.ko rule:"
grep -n -B2 -A10 '%.ko' "$HOME/build/gki-6.6.57/scripts/Makefile.modfinal" | head -25
