#!/bin/bash
DEV=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
echo "=== pahole from BTF: struct cfg80211_ops"
pahole -C cfg80211_ops "$DEV" 2>&1 | head -140
