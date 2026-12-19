#!/usr/bin/env bash
set -u
H="$HOME/build/gki-6.6.57/include/net/mac80211.h"
echo "=== iftype mentions ==="
grep -n 'iftype' "$H" | cut -c1-150 | head -20
echo
echo "=== supported_band struct ==="
grep -n -A20 'struct ieee80211_supported_band {' "$H" | cut -c1-120 | head -28
