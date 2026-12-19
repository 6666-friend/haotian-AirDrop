#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
grep -n 'fixed_tx_rate\|set_tx_rate_mask\|rate_mask\|tx_rate' android/io.c | head -20
echo "=== context"
N=$(grep -n 'rate_mask\|fixed_tx_rate' android/io.c | head -1 | cut -d: -f1)
[ -n "$N" ] && sed -n "$((N-20)),$((N+30))p" android/io.c
