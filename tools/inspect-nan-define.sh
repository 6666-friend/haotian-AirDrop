#!/bin/bash
Q=/home/<user>/build/wlan-popsicle/qcacld-3.0
echo "=== config_to_feature.h around WLAN_FEATURE_NAN (line 917)"
sed -n '905,925p' "$Q/configs/config_to_feature.h"
echo
echo "=== is config_to_feature.h force-included?"
grep -rn 'config_to_feature' "$Q/Kbuild" | head -5
grep -o '\-include [^ ]*config_to_feature[^ ]*' "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" | head -2
echo
echo "=== current .config anchor values"
grep -E '^CONFIG_QCA_CLD_WLAN|^CONFIG_ARM_SMMU|^CONFIG_CFG80211|^CONFIG_MAC80211|NL80211_TESTMODE' /home/<user>/build/out-gki/.config
echo
echo "=== Kconfig NL80211_TESTMODE deps"
grep -rn -B2 -A8 'config NL80211_TESTMODE' /home/<user>/build/gki-6.6.57/net/wireless/Kconfig
