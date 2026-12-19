#!/usr/bin/env bash
set -u
P="$HOME/build/wlan-popsicle/platform/cnss2"
echo "=== implementation ==="
grep -rn 'cnss_set_vendor_wonder_priv_data\|wonder_priv' "$P" --include=*.c --include=*.h 2>/dev/null | cut -c1-170 | head -20
echo
echo "=== full function body if found ==="
f=$(grep -rln 'cnss_set_vendor_wonder_priv_data' "$P" --include=*.c 2>/dev/null | head -1)
echo "file: ${f:-none}"
[ -n "${f:-}" ] && grep -n -A30 'cnss_set_vendor_wonder_priv_data's "$P" 2>/dev/null | head -1
if [ -n "${f:-}" ]; then
  ln=$(grep -n 'cnss_set_vendor_wonder_priv_data' "$f" | head -1 | cut -d: -f1)
  [ -n "$ln" ] && sed -n "$((ln-5)),$((ln+35))p" "$f" | cut -c1-140
fi
echo
echo "=== who reads wonder_priv / where used ==="
grep -rn 'wonder' "$P" --include=*.c 2>/dev/null | cut -c1-150 | head -20
