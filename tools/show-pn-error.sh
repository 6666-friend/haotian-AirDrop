#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
grep -rn 'discard rx due to PN error' --include=*.c . | head -3
F=$(grep -rl 'discard rx due to PN error' --include=*.c . | head -1)
echo "F=$F"
grep -n -B40 -A10 'discard rx due to PN error' "$F" | head -80
