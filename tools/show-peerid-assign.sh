#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c
grep -n 'peer_id =' "$F" | head -30
echo "=== prepare desc"
grep -n 'dp_tx_prepare_desc_single' "$F" | head -5
