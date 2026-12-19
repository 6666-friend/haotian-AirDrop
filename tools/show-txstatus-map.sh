#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
grep -rn 'dp_tx_hw_to_qdf' --include=*.c qca-wifi-host-cmn/dp | head -3
F=$(grep -rl 'dp_tx_hw_to_qdf' --include=*.c qca-wifi-host-cmn/dp | head -1)
grep -n -A30 'dp_tx_hw_to_qdf' "$F" | head -45
echo "=== hal tx completion status enum"
grep -rn 'HAL_TX_COMPLETION_STATUS' --include=*.h qca-wifi-host-cmn | head -10
