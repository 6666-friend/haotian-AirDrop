#!/usr/bin/env bash
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
export PATH="$CL:$PATH"
export LOCALVERSION=
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 WLAN_CTRL_NAME=wlan \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules > /tmp/bldfull.log 2>&1 || true
grep -n -i -B3 -A5 'error:' /tmp/bldfull.log | head -60
