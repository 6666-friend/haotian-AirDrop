#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
echo "=== emulate_*_chanctx in 6.6.57 mac80211 ==="
grep -rn 'ieee80211_emulate_.*chanctx' "$G/net/mac80211" "$G/include/net" 2>/dev/null | cut -c1-160 | head -20
echo
echo "=== __iftd annotation ==="
grep -rn '__iftd' "$G/include/net/mac80211.h" "$G/net/mac80211" 2>/dev/null | cut -c1-150 | head -10
echo
echo "=== iftype_data field in 6.6.57 ==="
grep -n -A12 'struct ieee80211_sband_iftype_data {' "$G/include/net/mac80211.h" 2>/dev/null | cut -c1-130 | head -25
echo
echo "=== what the MiAirDrop patch does to mac80211 (file list + intent) ==="
grep -E '^\+\+\+ b/net/mac80211/' "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" | sed 's|+++ b/||' | head -30
echo
echo "=== patch hunk headers mentioning emulate/iftd ==="
grep -n 'emulate_change_chanctx\|emulate_remove_chanctx\|__iftd' "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" | cut -c1-130 | head -20
