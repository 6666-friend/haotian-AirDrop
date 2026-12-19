#!/usr/bin/env bash
echo "=== new patch: definitions/calls of dp_wonder_tx_trace"
grep -n 'dp_wonder_tx_trace' /mnt/g/airdrop/artifacts/wlan-new.patch | head -20
echo "=== old patch"
grep -n 'dp_wonder_tx_trace' /home/<user>/build/miairdrop-ref/kernel/patches/wlan.patch | head -20
