#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== NL80211_IFTYPE_WDS in qcacld ==="
grep -rn 'NL80211_IFTYPE_WDS' "$Q" --include=*.c --include=*.h 2>/dev/null | cut -c1-160 | head -10
echo
echo "=== guards around it ==="
f=$(grep -rl 'NL80211_IFTYPE_WDS' "$Q" --include=*.c 2>/dev/null | head -1)
echo "file: $f"
[ -n "${f:-}" ] && grep -n -B8 'NL80211_IFTYPE_WDS' "$f" | head -30
