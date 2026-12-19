#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
grep -rn 'ieee80211_init_awdl_data_hdr\|int awdl_init_data' --include=*.c --include=*.h . | head -10
F=$(grep -rl 'ieee80211_init_awdl_data_hdr' --include=*.c owl | head -1)
echo "F=$F"
grep -n -A60 'int ieee80211_init_awdl_data_hdr' "$F" | head -80
echo "=== awdl_init_data"
G=$(grep -rl 'awdl_init_data' --include=*.c owl | head -2 | tail -1)
echo "G=$G"
grep -n -A40 'int awdl_init_data' "$G" | head -50
