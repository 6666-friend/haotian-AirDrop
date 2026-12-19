#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
grep -rn 'wt_peer_setup\|peer_setup_build\|WT_PEER_SETUP' --include=*.c --include=*.h qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c | head -10
echo "=== impl file"
grep -rln 'wt_peer_setup' --include=*.c qcacld-3.0 | head
