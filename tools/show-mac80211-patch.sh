#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/kernel/patches || exit 1
echo "=== mac80211 files in xiaomi-kernel.patch"
grep -n '^+++ b/net/mac80211/' xiaomi-kernel.patch | head -40
echo
echo "=== tx.c hunks"
grep -n '^diff --git a/net/mac80211/tx.c' xiaomi-kernel.patch
