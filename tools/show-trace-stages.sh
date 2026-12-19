#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c
grep -n 'dp_wonder_tx_trace' "$F"
echo "=== stage 3 caller context"
N=$(grep -n 'dp_wonder_tx_trace(soc, desc, 3' "$F" | head -1 | cut -d: -f1)
echo "N=$N"
[ -n "$N" ] && sed -n "$((N-30)),$((N+10))p" "$F"
