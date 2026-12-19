#!/usr/bin/env bash
cd /home/<user>/build || exit 1
echo "=== qcacld: fixed rate / rate mask"
grep -rn 'fixed_tx_rate\|FIXED_TX_RATE\|tx_rate_mask\|txrate' --include=*.c --include=*.h wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c | head -20
echo "=== wonder: fixed tx rate"
grep -rn 'FIXED_TX_RATE\|fixed_tx_rate' --include=*.c --include=*.h wonder-6.6 | head -20
