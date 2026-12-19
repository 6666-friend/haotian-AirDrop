#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
F=qcacld-3.0/core/hdd/src/wlan_hdd_main.c
echo "=== 21520-21645"
sed -n '21520,21645p' "$F"
echo
echo "=== 22700-22760"
sed -n '22700,22760p' "$F"
