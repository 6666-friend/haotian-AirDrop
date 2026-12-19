#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
echo "=== mac80211.h size / band struct location ==="
ls -la "$G/include/net/mac80211.h"
grep -c 'ieee80211_supported_band' "$G/include/net/mac80211.h" || true
grep -rn 'struct ieee80211_supported_band {' "$G/include/net/" | head -3
echo
echo "=== any 'wonder' in GKI mac80211 / cfg80211 ? ==="
grep -ril 'wonder' "$G/net/mac80211" "$G/net/wireless" "$G/include/net" 2>/dev/null | head -10 || echo "(none)"
echo
echo "=== 'wonder' in MiAirDrop's mac80211 patch (Kconfig/Makefile hunks) ==="
grep -n 'wonder' "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" | cut -c1-130 | head -20
echo
echo "=== does the patch add a mac80211 Kconfig option? ==="
awk '/^diff --git a\/net\/mac80211\/Kconfig/,/^diff --git a\/net\/mac80211\/Makefile/' \
  "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" | grep -E '^\+' | cut -c1-120 | head -30
