#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/kernel/patches || exit 1
echo "=== PN related in wlan.patch"
grep -n -i 'pn_check\|pn error\|pn_error\|replay\|cipher' wlan.patch | head -20
echo
echo "=== config changes in patches"
grep -n '^\+.*CONFIG_\|^-.*CONFIG_' *.patch | grep -iE 'wlan|wifi|pn|replay|rx|reo|data' | head -30
