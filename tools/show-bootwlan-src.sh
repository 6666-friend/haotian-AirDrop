#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
F=qcacld-3.0/core/hdd/src/wlan_hdd_main.c
echo "=== around 22940-23020"
sed -n '22940,23020p' "$F"
echo
echo "=== callers of the create helpers"
grep -n 'wlan_hdd_state_ctrl_param_create\|wlan_hdd_state_ctrl_param_destroy\|hdd_create_sysfs\|wlan_hdd_boot_fn\|hdd_boot_fn' "$F" | head -20
