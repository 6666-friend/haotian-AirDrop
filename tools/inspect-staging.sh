#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
W="$HOME/build/wlan-popsicle"
echo "=== auto.conf has QCA_CLD_WLAN? ==="
grep -c 'QCA_CLD_WLAN' "$HOME/build/out-gki/include/config/auto.conf" 2>/dev/null || echo 0
echo
echo "=== qcacld Kconfig: source/menu lines ==="
grep -n 'source\|^menu\|^config QCA_CLD_WLAN' "$W/qcacld-3.0/Kconfig" | head -20
echo "... total lines: $(wc -l < "$W/qcacld-3.0/Kconfig")"
echo
echo "=== GKI drivers/staging/Kconfig ==="
head -20 "$G/drivers/staging/Kconfig"
echo
echo "=== GKI drivers/staging/Makefile ==="
head -20 "$G/drivers/staging/Makefile"
echo
echo "=== sizes ==="
du -sh "$W/qcacld-3.0" "$W/fw-api" "$W/platform" 2>/dev/null
echo
echo "=== does drivers/staging/qcacld-3.0 already exist? ==="
ls -la "$G/drivers/staging/" | grep -i -E 'qcacld|fw-api|platform' || echo "(absent)"
