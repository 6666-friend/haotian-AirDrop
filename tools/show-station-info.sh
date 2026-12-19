#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
F=$(grep -rl 'SET_STATION_INFO' --include=*.c android | head -1)
echo "F=$F"
grep -n -B10 -A40 'SET_STATION_INFO' "$F" | head -80
