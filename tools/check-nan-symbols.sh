#!/bin/bash
OUT=/home/<user>/build/out-gki
Q=/home/<user>/build/wlan-popsicle/qcacld-3.0
echo "=== autoconf.h"
grep -n 'QCACLD_FEATURE_NAN\|NL80211_TESTMODE' "$OUT/include/generated/autoconf.h" "$OUT/include/config/auto.conf" 2>/dev/null
echo
echo "=== .config"
grep -n 'QCACLD_FEATURE_NAN\|NL80211_TESTMODE' "$OUT/.config"
echo
echo "=== Kbuild context around 4035"
sed -n '4028,4040p' "$Q/Kbuild"
echo
echo "=== does the cmd file mention CONFIG_QCACLD_FEATURE_NAN? (no, cmd files do not carry config)"
grep -c 'QCACLD_FEATURE_NAN' "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" || true
echo
echo "=== does the .ko actually contain the NAN callbacks?"
readelf -sW /home/<user>/build/ko-out/qca_cld3_peach_v2.ko | grep -E 'wlan_hdd_cfg80211_(start_nan|stop_nan|add_nan_func|del_nan_func|nan_change_conf)' || echo "  NONE -> NAN block was compiled out"
