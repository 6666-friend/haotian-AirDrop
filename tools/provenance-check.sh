#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle"
echo "=== dev_open usages ==="
grep -rn '\bdev_open(' "$W" --include=*.c 2>/dev/null | cut -c1-160 | head -10
echo
echo "=== wireless_send_event usages ==="
grep -rn 'wireless_send_event' "$W" --include=*.c 2>/dev/null | cut -c1-160 | head -10
echo
echo "=== are these in the MiAirDrop patch? ==="
grep -n 'dev_open\|wireless_send_event' "$HOME/build/miairdrop-ref/kernel/patches/wlan.patch" | cut -c1-120 | head -10
echo
echo "=== __dynamic_pr_debug -> CONFIG_DYNAMIC_DEBUG state ==="
grep -E '^CONFIG_DYNAMIC_DEBUG|^# CONFIG_DYNAMIC_DEBUG' "$HOME/build/out-gki/.config" | head -3
grep -E '^CONFIG_DYNAMIC_DEBUG' "$G"/arch/arm64/configs/gki_defconfig 2>/dev/null | head -3
echo
echo "=== cnss_set_vendor_wonder_priv_data definition ==="
grep -rn 'cnss_set_vendor_wonder_priv_data' "$W" --include=*.c --include=*.h 2>/dev/null | cut -c1-150 | head -10
