#!/bin/bash
Q=/home/<user>/build/wlan-popsicle/qcacld-3.0
OUT=/home/<user>/build/out-gki
echo "=== mtimes"
ls -la --time-style=full-iso "$OUT/.config" "$OUT/include/generated/autoconf.h" \
       "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" 2>/dev/null
echo
echo "=== Kbuild: testmode flags"
grep -n 'TESTMODE' "$Q/Kbuild" | head -20
echo
echo "=== Kconfig: testmode symbols"
grep -rn -A4 'config .*TESTMODE' "$Q/Kconfig" 2>/dev/null | head -40
echo
echo "=== config_to_feature.h: TESTMODE / NAN mapping"
grep -n 'TESTMODE\|WLAN_FEATURE_NAN' "$Q/configs/config_to_feature.h" | head
echo
echo "=== cfg80211 core.c 450..480 (wiphy_new_nm warn)"
sed -n '450,480p' /home/<user>/build/gki-6.6.57/net/wireless/core.c
