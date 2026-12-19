#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
grep -rn 'struct hal_tx_completion_status' --include=*.h . | head -5
F=$(grep -rl 'struct hal_tx_completion_status {' --include=*.h . | head -1)
echo "F=$F"
N=$(grep -n 'struct hal_tx_completion_status {' "$F" | cut -d: -f1)
sed -n "${N},$((N+45))p" "$F"
echo "=== status enum (search TX_COMPLETION_STATUS)"
grep -rn 'TX_COMPLETION_STATUS' --include=*.h . | head -15
