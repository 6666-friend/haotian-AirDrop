#!/usr/bin/env bash
cd /home/<user>/build/wonder-6.6 || exit 1
echo "=== invalid-peer code"
grep -rn 'invalid-peer' . | head -10
echo
echo "=== around it"
F=$(grep -rl 'invalid-peer' . | head -1)
[ -n "$F" ] && grep -n -B25 -A10 'invalid-peer' "$F" | head -80
