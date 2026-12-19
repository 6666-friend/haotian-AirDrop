#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== WLAN_CTRL_NAME defs"
grep -rn 'WLAN_CTRL_NAME' --include=*.h --include=*.mk --include=Makefile --include=Kbuild --include=*.config . 2>/dev/null | head -20
echo
echo "=== config files"
ls ~/build/wlan-popsicle/*.config ~/build/*.config 2>/dev/null | head
grep -rn 'WLAN_CTRL_NAME\|QDSS\|CONFIG_WLAN' ~/build/*.config 2>/dev/null | head -20
