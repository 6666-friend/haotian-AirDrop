#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
F=qcacld-3.0/core/hdd/src/wlan_hdd_main.c
echo "=== guareds around the loader struct (300-360)"
sed -n '300,360p' "$F"
echo
echo "=== calls of wlan_init_sysfs / hdd_sysfs_cleanup"
grep -n 'wlan_init_sysfs\|hdd_sysfs_cleanup' "$F"
