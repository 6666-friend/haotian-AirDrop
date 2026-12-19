#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
grep -rn 'awdl_init_full_data_frame' --include=*.c --include=*.h . | head
F=$(grep -rl 'awdl_init_full_data_frame' --include=*.c owl | head -1)
echo "F=$F"
grep -n -A80 'awdl_init_full_data_frame' "$F" | head -110
