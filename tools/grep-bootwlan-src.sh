#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== boot_wlan references"
grep -rn 'boot_wlan' --include=*.c --include=*.h qcacld-3.0/ | head -20
echo
echo "=== wlan_hdd_state / /dev/wlan class"
grep -rn 'wlan_hdd_state\|"wlan"\|DEVICE_NAME\|wlan_loader' qcacld-3.0/core/hdd/src/wlan_hdd_main.c | head -20
