#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== maxTxPower refs"
grep -rn 'maxTxPower' qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c qcacld-3.0/core/wma/src/wma_wonder*.c qcacld-3.0/core/lim/ 2>/dev/null | head -20
echo "=== session->maxTxPower set where"
grep -rn 'maxTxPower =' qcacld-3.0/ --include=*.c | head -20
