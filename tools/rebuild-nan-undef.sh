#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== all WLAN_FEATURE_NAN injection points ==="
grep -rn 'WLAN_FEATURE_NAN' "$Q/Kbuild" "$Q/Kconfig" 2>/dev/null | head -8

echo
echo "=== manual clean ==="
find "$Q" -name '*.o' -delete 2>/dev/null || true
find "$Q" -name '.*.cmd' -delete 2>/dev/null || true
rm -f "$Q"/*.ko "$Q"/*.mod "$Q"/*.mod.c "$Q"/*.mod.o "$Q"/modules.order "$Q"/Module.symvers 2>/dev/null || true

echo "=== rebuild with -UWLAN_FEATURE_NAN ==="
LOG="$HOME/build/logs/nan-undefined.log"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1 -UWLAN_FEATURE_NAN" \
  -j"$(nproc)" modules > "$LOG" 2>&1 || { echo BUILD-FAILED; tail -20 "$LOG"; exit 1; }

echo "compiled: $(grep -c 'CC \[M\]' "$LOG")"
tail -2 "$LOG"

KO="$Q/qca_cld3_peach_v2.ko"
[ -f "$KO" ] || { echo "NO .ko"; exit 1; }
cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
  -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
cp "$HOME/build/ko-out/qca_cld3_peach_v2.ko" /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko

echo
echo "=== verify NAN actually gone ==="
echo "  -U in cmd: $(grep -c 'UWLAN_FEATURE_NAN' "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" 2>/dev/null || echo 0)"
echo "  NAN callbacks in .ko: $("$CL/llvm-nm" "$KO" 2>/dev/null | grep -c 'wlan_hdd_cfg80211_start_nan')"
modinfo "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -E 'vermagic|^name'
ls -la /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko | awk '{print "  size:", $5}'
