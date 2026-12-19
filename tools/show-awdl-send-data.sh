#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
grep -rn 'awdl_send_data' --include=*.c . | head -5
F=$(grep -rl 'void awdl_send_data\|int awdl_send_data' --include=*.c . | head -1)
echo "F=$F"
grep -n -A80 'awdl_send_data' "$F" | head -100
