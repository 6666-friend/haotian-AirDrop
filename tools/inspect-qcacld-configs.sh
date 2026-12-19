#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== sun_gki_peach-v2_defconfig ==="
head -30 "$Q/configs/sun_gki_peach-v2_defconfig" 2>/dev/null
echo "... total lines: $(wc -l < "$Q/configs/sun_gki_peach-v2_defconfig" 2>/dev/null)"
echo
echo "=== sun_consolidate_peach-v2_defconfig ==="
head -30 "$Q/configs/sun_consolidate_peach-v2_defconfig" 2>/dev/null
echo "... total lines: $(wc -l < "$Q/configs/sun_consolidate_peach-v2_defconfig" 2>/dev/null)"
echo
echo "=== platform dir configs ==="
ls "$HOME/build/wlan-popsicle/platform/" 2>/dev/null | head -20
ls "$HOME/build/wlan-popsicle/platform/configs" 2>/dev/null | head -10
echo
echo "=== qcacld Kbuild head ==="
head -30 "$Q/Kbuild" 2>/dev/null
