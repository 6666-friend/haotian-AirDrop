#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
grep -n -A60 'int ieee80211_init_awdl_hdr' owl/tx.c | head -80
echo "=== action hdr"
grep -n -A30 'int ieee80211_init_awdl_action_hdr' owl/tx.c | head -40
