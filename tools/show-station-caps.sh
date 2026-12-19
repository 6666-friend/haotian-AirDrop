#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
echo "=== callers of wnl_set_station_info"
grep -rn 'wnl_set_station_info' --include=*.c android | head
F=android/station.c
[ -f $F ] || F=$(grep -rl 'wnl_set_station_info' --include=*.c android | head -1)
echo "F=$F"
grep -n -B5 -A45 'wnl_set_station_info' "$F" | head -120
