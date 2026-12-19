#!/usr/bin/env bash
set -u
OUT="$HOME/build/out-gki"
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== QCA_CLD_WLAN in .config / auto.conf ==="
grep -E 'QCA_CLD_WLAN' "$OUT/.config" || echo "  (absent from .config)"
grep -E 'QCA_CLD_WLAN' "$OUT/include/config/auto.conf" || echo "  (absent from auto.conf)"
echo
echo "=== modules.order in module dir ==="
cat "$Q/modules.order" 2>/dev/null || echo "  (missing)"
echo
echo "=== fragment content ==="
cat "$HOME/build/fragments/99-qcacld-module.fragment"
echo
echo "=== Kconfig hook still present? ==="
tail -3 "$HOME/build/gki-6.6.57/drivers/staging/Kconfig"
