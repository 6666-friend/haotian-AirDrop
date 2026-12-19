#!/usr/bin/env bash
set -u
R="$HOME/build/abk-ref"
echo "=== data/ layout ==="
find "$R/data" -maxdepth 2 -type f 2>/dev/null | head -20
echo
echo "=== any 6.6.118 / commit pins? ==="
grep -rn '6\.6\.118\|118' "$R/data" 2>/dev/null | head -10
echo
echo "=== gki_fetch.py: how does it resolve commits? ==="
sed -n '1,60p' "$R/scripts/gki_fetch.py" 2>/dev/null
