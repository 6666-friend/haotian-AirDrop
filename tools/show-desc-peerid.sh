#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c
grep -n 'desc->peer_id\|tx_desc->peer_id' "$F" | head -20
echo "=== header def of peer_id in dp_tx_desc"
grep -rn 'peer_id' /home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx_desc.h 2>/dev/null | head
grep -rn 'struct dp_tx_desc_s' /home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/*.h | head -3
