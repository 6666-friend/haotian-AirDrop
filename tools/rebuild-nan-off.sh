#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== how WLAN_FEATURE_NAN is enabled in Kbuild ==="
grep -n 'WLAN_FEATURE_NAN' "$Q/Kbuild" | head -5

echo
echo "=== clean ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$Q" clean >/dev/null 2>&1 || true

echo "=== rebuild with CONFIG_WLAN_FEATURE_NAN=n ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 \
  CONFIG_WLAN_FEATURE_NAN=n \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules 2>&1 | tail -5

KO="$Q/qca_cld3_peach_v2.ko"
[ -f "$KO" ] || { echo "NO .ko"; exit 1; }
cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
  -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
cp "$HOME/build/ko-out/qca_cld3_peach_v2.ko" /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko

echo
echo "=== verify: NAN flag gone? ==="
grep -o '\-DWLAN_FEATURE_NAN' "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" 2>/dev/null | head -1 || echo "  (NAN flag removed)"
modinfo "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -E 'vermagic|^name'
