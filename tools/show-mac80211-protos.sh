#!/usr/bin/env bash
set -u
H="$HOME/build/gki-6.6.57/include/net/mac80211.h"
echo "=== chanctx ops prototypes ==="
grep -n 'add_chanctx\|remove_chanctx\|change_chanctx' "$H" | cut -c1-160 | head -12
echo
echo "=== iftype_data field in sband_iftype_data ==="
grep -n -B2 -A8 'iftype_data;' "$H" | cut -c1-130 | head -20
echo
echo "=== sband_iftype_data struct ==="
grep -n -A14 'struct ieee80211_sband_iftype_data {' "$H" | cut -c1-120 | head -20
