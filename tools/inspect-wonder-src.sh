#!/usr/bin/env bash
set -u
W="$HOME/build/miairdrop-ref/kernel/wonder"
echo "=== files ==="
ls -la "$W"
echo
echo "=== includes in wondertap.c ==="
grep -n '#include' "$W/wondertap.c" | head -30
echo
echo "=== extern symbols referenced ==="
grep -n 'wlan_drv_wondertap_ops\|EXPORT_SYMBOL\|MODULE_ALIAS\|module_mac80211' "$W/wondertap.c" | head -20
echo
echo "=== Bazel defines for the wonder target ==="
grep -rn 'wonder_xiaomi\|miairdrop-wonder' "$HOME/build/miairdrop-ref/kernel/tree/build/"*.bzl 2>/dev/null | head -10
find "$HOME/build/miairdrop-ref/kernel/tree/build" -name '*.bzl' 2>/dev/null | head
