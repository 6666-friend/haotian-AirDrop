#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== qdf context name table"
grep -rn 'kworke' --include=*.c --include=*.h . | head -5
echo
echo "=== definition (a few lines around)"
F=$(grep -rln 'kworke' --include=*.c . | head -1)
[ -n "$F" ] && grep -n 'kworke' -B8 -A6 "$F" | head -30
