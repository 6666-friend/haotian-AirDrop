#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/kernel/patches || exit 1
echo "=== wonder mentions in xiaomi-kernel.patch"
grep -n -i 'wonder' xiaomi-kernel.patch | head -30
echo
echo "=== mac80211 hunk headers"
grep -n '^@@' xiaomi-kernel.patch | head -20
