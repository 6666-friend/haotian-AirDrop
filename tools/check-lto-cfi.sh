#!/usr/bin/env bash
set -u
echo "=== LTO / CFI in each config ==="
for d in out-vmlinux out-gki; do
  echo "--- $d"
  grep -E '^CONFIG_LTO|^CONFIG_CFI|^# CONFIG_LTO|^# CONFIG_CFI' "$HOME/build/$d/.config" | head -8
done

echo
echo "=== which fragment turns LTO off? ==="
grep -n 'LTO\|CFI' "$HOME/build/wlan-popsicle/qcacld-3.0/configs/sun_gki_peach-v2_defconfig" \
  "$HOME/build/wlan-popsicle/qcacld-3.0/configs/sun_consolidate_peach-v2_defconfig" 2>/dev/null | head -10
grep -rn 'LTO\|CFI' "$HOME/build/fragments/"*.fragment 2>/dev/null | head -10
echo
echo "=== gki_defconfig itself ==="
grep -E '^CONFIG_LTO|^CONFIG_CFI' "$HOME/build/gki-6.6.57/arch/arm64/configs/gki_defconfig" | head -5
