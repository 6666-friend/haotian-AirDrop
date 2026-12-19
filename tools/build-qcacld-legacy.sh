#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
FRAG="$HOME/build/fragments"
export PATH="$CL:$PATH"
export LOCALVERSION=

cat > "$FRAG/99-qcacld-module.fragment" <<'EOF'
CONFIG_QCA_CLD_WLAN=m
CONFIG_ARM_SMMU=y
EOF

cd "$G" || exit 1

echo "=== merge =m override + prepare (regenerates auto.conf) ==="
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" \
  "$FRAG/99-qcacld-module.fragment" 2>&1 | tail -6
make -s O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -5
make -s O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -10

echo "=== verify ==="
grep -E '^CONFIG_QCA_CLD_WLAN' "$OUT/.config"
grep -E '^CONFIG_QCA_CLD_WLAN' "$OUT/include/config/auto.conf" || echo "!! not in auto.conf"
echo "kernel.release = $(cat "$OUT/include/config/kernel.release")"

echo
echo "=== build ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" \
  MODNAME=qca_cld3_peach_v2 \
  WLAN_ROOT="$Q" \
  WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" \
  WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 \
  CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error" \
  -j"$(nproc)" modules 2>&1 | tail -80

echo
echo "=== artefacts ==="
ls -la "$Q"/*.ko 2>/dev/null && modinfo "$Q"/*.ko 2>/dev/null | head -20 || echo "(no .ko)"
