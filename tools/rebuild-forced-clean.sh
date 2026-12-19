#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== manual clean (make clean is unreliable for external modules here) ==="
find "$Q" -name '*.o' -delete 2>/dev/null || true
find "$Q" -name '.*.cmd' -delete 2>/dev/null || true
rm -f "$Q"/*.ko "$Q"/*.mod "$Q"/*.mod.c "$Q"/*.mod.o "$Q"/modules.order "$Q"/Module.symvers 2>/dev/null || true
echo "remaining .o: $(find "$Q" -name '*.o' | wc -l)"

echo
echo "=== rebuild ==="
LOG="$HOME/build/logs/nan-off-build2.log"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules > "$LOG" 2>&1 || { echo BUILD-FAILED; tail -15 "$LOG"; exit 1; }
echo "compiled: $(grep -c 'CC \[M\]' "$LOG") objects"
tail -3 "$LOG"

KO="$Q/qca_cld3_peach_v2.ko"
cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
  -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
cp "$HOME/build/ko-out/qca_cld3_peach_v2.ko" /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko
echo
echo "NAN flag in cmd: $(grep -c 'DWLAN_FEATURE_NAN' "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" 2>/dev/null || echo 0)"
modinfo "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -E 'vermagic|^name'
