#!/bin/bash
# Compare layout-affecting Kconfig symbols between the device's own kernel
# config (/proc/config.gz snapshot) and the local 6.6.57 build config.
DEVCFG=/mnt/g/airdrop/artifacts/device/config.gz
LOCAL=/home/<user>/build/out-gki/.config

zcat "$DEVCFG" > /tmp/dev.config 2>/dev/null || cp "$DEVCFG" /tmp/dev.config

echo "=== device kernel config: wifi / networking bits"
grep -E 'CONFIG_(NL80211_TESTMODE|CFG80211_WEXT|CFG80211=|CFG80211_DEBUGFS|CFG80211_CERTIFICATION_ONUS|MAC80211=|MAC80211_MESH|CFG80211_SINGLE_NETDEV|WLAN_VENDOR|MODVERSIONS|MODULE_SIG|DEBUG_INFO_BTF)' /tmp/dev.config | sort

echo
echo "=== local build config: same bits"
grep -E 'CONFIG_(NL80211_TESTMODE|CFG80211_WEXT|CFG80211=|CFG80211_DEBUGFS|CFG80211_CERTIFICATION_ONUS|MAC80211=|MAC80211_MESH|CFG80211_SINGLE_NETDEV|WLAN_VENDOR|MODVERSIONS|MODULE_SIG|DEBUG_INFO_BTF)' "$LOCAL" | sort

echo
echo "=== device kernel release"
grep -E 'CONFIG_LOCALVERSION' /tmp/dev.config
