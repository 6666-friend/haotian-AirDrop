#!/usr/bin/env bash
F=/home/<user>/build/gki-6.6.57/net/mac80211/tx.c
N=$(grep -n '^netdev_tx_t ieee80211_monitor_start_xmit' "$F" | cut -d: -f1)
echo "N=$N"
sed -n "${N},$((N+120))p" "$F"
