#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.118"
W="$HOME/build/wlan-popsicle"
OUT="$HOME/build/out-6118"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEVCONF="$HOME/build/stock-abi/device.config"
FRAG="$HOME/build/fragments"
export PATH="$CL:$PATH"
export LOCALVERSION=

mkdir -p "$OUT"

echo "=== hook WLAN tree into 6.6.118 ==="
ln -sfn "$W/qcacld-3.0" "$G/drivers/staging/qcacld-3.0"
ln -sfn "$W/fw-api"     "$G/drivers/staging/fw-api"
ln -sfn "$W/platform"   "$G/drivers/staging/platform"
if ! grep -q 'qcacld-3.0/Kconfig' "$G/drivers/staging/Kconfig"; then
  printf '\n# AirDrop: Qualcomm WLAN driver (out-of-tree, built as module)\nsource "drivers/staging/qcacld-3.0/Kconfig"\n' >> "$G/drivers/staging/Kconfig"
fi
mkdir -p "$G/device/misc/hwid"
cp -f "$HOME/build/gki-6.6.57/drivers/misc/hwid/hwid.h" "$G/device/misc/hwid/hwid.h" 2>/dev/null || true
ls -la "$G/device/misc/hwid/"

echo
echo "=== seed .config from the device ==="
cp "$DEVCONF" "$OUT/.config"

cat > "$FRAG/05-device-build.fragment" <<'EOF'
CONFIG_LOCALVERSION="-android15-8-4k"
# CONFIG_LOCALVERSION_AUTO is not set
# CONFIG_DEBUG_INFO is not set
# CONFIG_DEBUG_INFO_BTF is not set
# CONFIG_DEBUG_INFO_BTF_MODULES is not set
EOF

echo "=== merge qcacld + build fragments ==="
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" \
  "$W/qcacld-3.0/configs/sun_gki_peach-v2_defconfig" \
  "$W/qcacld-3.0/configs/sun_consolidate_peach-v2_defconfig" \
  "$FRAG/05-device-build.fragment" \
  "$FRAG/99-qcacld-module.fragment" 2>&1 | tail -6

make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -6
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -6

echo
echo "=== key config ==="
grep -E '^CONFIG_(LOCALVERSION|QCA_CLD_WLAN|ARM_SMMU|MODVERSIONS)=' "$OUT/.config"
echo "kernel.release = $(cat "$OUT/include/config/kernel.release" 2>/dev/null)"

echo
echo "=== build vmlinux ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 -j"$(nproc)" vmlinux 2>&1 | tail -12

echo
ls -la "$OUT/vmlinux.symvers" 2>/dev/null || echo "(no vmlinux.symvers)"
wc -l "$OUT/vmlinux.symvers" 2>/dev/null || true
