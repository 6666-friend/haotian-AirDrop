#!/usr/bin/env bash
set -u
echo "=== fragments ==="
for f in "$HOME"/build/fragments/*; do
  echo "--- $f"
  cat "$f"
  echo
done
echo "=== Kconfig hook (tail) ==="
tail -4 "$HOME/build/gki-6.6.57/drivers/staging/Kconfig"
echo
echo "=== symlinks in drivers/staging ==="
ls -la "$HOME/build/gki-6.6.57/drivers/staging/" | grep -E 'qcacld|fw-api|platform'
echo
echo "=== device/misc/hwid ==="
ls -la "$HOME/build/gki-6.6.57/device/misc/hwid/" 2>/dev/null || echo "(absent)"
echo
echo "=== key config values in out-gki ==="
grep -E '^CONFIG_(LOCALVERSION|LOCALVERSION_AUTO|QCA_CLD_WLAN|ARM_SMMU|MAC80211|CFG80211|DYNAMIC_DEBUG|DEBUG_INFO|DEBUG_INFO_BTF|MODVERSIONS)=' "$HOME/build/out-gki/.config" 2>/dev/null
echo "--- off ones:"
grep -E '^# CONFIG_(DEBUG_INFO|DEBUG_INFO_BTF|DYNAMIC_DEBUG)' "$HOME/build/out-gki/.config" 2>/dev/null | head -5
