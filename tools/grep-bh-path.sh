#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== local_bh_disable / _bh locks in the wonder + passthrough paths"
grep -rn 'local_bh_disable\|local_bh_enable' \
	qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c \
	qcacld-3.0/core/hdd/src/wlan_hdd_main.c \
	qcacld-3.0/core/hdd/src/wlan_hdd_power.c 2>/dev/null | head -10
echo
echo "=== hdd_passthrough_map_tx_pool"
grep -rn 'hdd_passthrough_map_tx_pool' --include=*.c qcacld-3.0/ | head -3
echo
echo "=== sme_send_passthrough_channel_change_req definition"
grep -rn 'sme_send_passthrough_channel_change_req' --include=*.c qcacld-3.0/ | head -3
