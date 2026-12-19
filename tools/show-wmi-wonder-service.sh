#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== wma_main.c around 5680-5700"
sed -n '5675,5705p' qcacld-3.0/core/wma/src/wma_main.c
echo
echo "=== wmi_wonder_service_enabled definition"
grep -rn 'wmi_wonder_service_enabled' --include=*.c --include=*.h . | head -10
F=$(grep -rl 'wmi_wonder_service_enabled' --include=*.c . | head -1)
echo "file=$F"
grep -n -B10 -A25 'wmi_wonder_service_enabled' "$F" | head -60
echo
echo "=== hdd_main 2175-2190"
sed -n '2172,2192p' qcacld-3.0/core/hdd/src/wlan_hdd_main.c
