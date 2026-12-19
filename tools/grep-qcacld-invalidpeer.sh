#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== invalid-peer"
grep -rn 'invalid-peer' . 2>/dev/null | head -10
echo
echo "=== raw RX delivery"
grep -rn 'Wonder raw' qcacld-3.0/ 2>/dev/null | head -20
