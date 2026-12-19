#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
WD="$HOME/build/wonder-6.6"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== state of module dirs ==="
for d in "$Q" "$WD"; do
  echo "--- $d"
  ls -la "$d" | grep -E '\.(ko|o|mod|mod\.o|mod\.c|order)$|modules.order' | head -12
done

echo
echo "=== retry qca_cld3 (no deletions) ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error" -j"$(nproc)" modules 2>&1 | tail -12

echo
echo "=== retry wonder ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$WD" CONFIG_ANDROID_WONDER=m \
  KCFLAGS="-Wno-error" -j"$(nproc)" modules 2>&1 | tail -12

echo
echo "=== artefacts ==="
ls -la "$Q/qca_cld3_peach_v2.ko" "$WD/wonder.ko" 2>/dev/null || true
