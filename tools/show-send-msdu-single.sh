#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c
echo "=== dp_tx_send_msdu_single signature/location"
grep -n 'dp_tx_send_msdu_single' "$F" | head
N=$(grep -n '^dp_tx_send_msdu_single\|qdf_nbuf_t dp_tx_send_msdu_single\|dp_tx_send_msdu_single(struct' "$F" | head -1 | cut -d: -f1)
echo "N=$N"
sed -n "${N},$((N+80))p" "$F"
