#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c
grep -n 'peer_id' "$F" | head -40
echo "=== prepare_desc_single"
N=$(grep -n '^dp_tx_prepare_desc_single' "$F" | cut -d: -f1)
echo "N=$N"
sed -n "${N},$((N+70))p" "$F" | head -80
