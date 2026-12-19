#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
W="$HOME/build/wlan-popsicle"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== qcacld Kconfig head (dependencies?) ==="
head -12 "$W/qcacld-3.0/Kconfig"

echo
echo "=== symlink trees into GKI source ==="
ln -sfn "$W/qcacld-3.0" "$G/drivers/staging/qcacld-3.0"
ln -sfn "$W/fw-api"     "$G/drivers/staging/fw-api"
ln -sfn "$W/platform"   "$G/drivers/staging/platform"
ls -la "$G/drivers/staging/" | grep -E 'qcacld|fw-api|platform'

echo
echo "=== hook Kconfig into drivers/staging/Kconfig ==="
K="$G/drivers/staging/Kconfig"
if ! grep -q 'qcacld-3.0/Kconfig' "$K"; then
  cp "$K" "$K.orig.airdrop"
  printf '\n# AirDrop: Qualcomm WLAN driver (out-of-tree, built as module)\nsource "drivers/staging/qcacld-3.0/Kconfig"\n' >> "$K"
  echo "appended"
else
  echo "already hooked"
fi
tail -5 "$K"

echo
echo "=== re-merge qcacld fragments then olddefconfig ==="
cd "$G"
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" \
  "$OUT/.config" \
  "$W/qcacld-3.0/configs/sun_gki_peach-v2_defconfig" \
  "$W/qcacld-3.0/configs/sun_consolidate_peach-v2_defconfig" \
  "$HOME/build/fragments/00-haotian-localversion.fragment" 2>&1 | tail -8

make -s O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -20

echo
echo "=== verify symbols survived ==="
for s in CONFIG_QCA_CLD_WLAN CONFIG_BERYLLIUM CONFIG_CNSS_PEACH_V2 CONFIG_LOCALVERSION; do
  v=$(grep -E "^${s}=" "$OUT/.config" 2>/dev/null || echo "(absent)")
  printf '%-28s %s\n' "$s" "$v"
done
echo "--- auto.conf:"
grep -c 'QCA_CLD_WLAN\|BERYLLIUM' "$OUT/include/config/auto.conf" 2>/dev/null || echo "0 (auto.conf not regenerated)"
