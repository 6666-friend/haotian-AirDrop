#!/usr/bin/env bash
set -u
W="$HOME/build/miairdrop-ref/kernel/wonder"
G="$HOME/build/gki-6.6.57"

echo "=== __iftd occurrences in wonder ==="
grep -rn '__iftd' "$W" | cut -c1-140
echo
echo "=== emulate chanctx usage in wonder ==="
grep -rn 'emulate_.*chanctx' "$W" | cut -c1-140
echo
echo "=== what ops does wonder register (ieee80211_ops) ==="
grep -n -B3 -A45 'static const struct ieee80211_ops' "$W/mac80211.c" | cut -c1-110 | head -70
echo
echo "=== 6.6.57 mac80211: any emulate helpers at all? ==="
grep -rn 'emulate' "$G/net/mac80211/chan.c" 2>/dev/null | cut -c1-140 | head -10
echo
echo "=== 6.6.57 sband iftype data struct ==="
grep -n -A20 'struct ieee80211_sband_iftype_data' "$G/include/net/mac80211.h" 2>/dev/null | cut -c1-120 | head -30
