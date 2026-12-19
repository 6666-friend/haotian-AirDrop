#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
grep -rn 'awdl_can_send_unicast_in' . | head -5
F=$(grep -rl 'awdl_can_send_unicast_in' --include=*.c . | head -1)
echo "F=$F"
grep -n -A70 'awdl_can_send_unicast_in' "$F" | head -90
