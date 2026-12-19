#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== final build (modpost warnings allowed, for verification only) ==="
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
  KBUILD_MODPOST_WARN=1 \
  KCFLAGS="-Wno-error" \
  -j"$(nproc)" modules 2>&1 | tail -15

echo
echo "=== artefact ==="
ls -la "$Q"/*.ko 2>/dev/null || echo "(no .ko)"
KO="$Q/qca_cld3_peach_v2.ko"
if [ -f "$KO" ]; then
  echo "--- size: $(du -h "$KO" | cut -f1)"
  echo "--- vermagic:"
  strings "$KO" | grep -E '^6\.6\.[0-9]+' | head -3
  echo "--- modinfo:"
  modinfo "$KO" 2>/dev/null | head -12
  echo "--- undefined symbol count:"
  nm -u "$KO" 2>/dev/null | wc -l
fi
