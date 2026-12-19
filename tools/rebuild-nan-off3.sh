#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
F="$HOME/build/fragments/99-qcacld-module.fragment"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== disable CONFIG_QCACLD_FEATURE_NAN ==="
grep -q 'QCACLD_FEATURE_NAN' "$F" || printf '# CONFIG_QCACLD_FEATURE_NAN is not set\n' >> "$F"
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" "$F" >/dev/null 2>&1
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -3
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -3
grep -E 'QCACLD_FEATURE_NAN' "$OUT/.config" | head -3

echo
echo "=== clean rebuild (count compile lines) ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$Q" clean >/dev/null 2>&1 || true
LOG="$HOME/build/logs/nan-off-build.log"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules > "$LOG" 2>&1 || { echo BUILD-FAILED; tail -20 "$LOG"; exit 1; }

echo "compiled objects: $(grep -c 'CC \[M\]' "$LOG")"
tail -3 "$LOG"

KO="$Q/qca_cld3_peach_v2.ko"
[ -f "$KO" ] || { echo "NO .ko"; exit 1; }
cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
  -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
cp "$HOME/build/ko-out/qca_cld3_peach_v2.ko" /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko

echo
echo "=== verify ==="
echo "DWLAN_FEATURE_NAN in .cmd: $(grep -c 'DWLAN_FEATURE_NAN' "$Q/core/hdd/src/.wlan_hdd_cfg80211.o.cmd" 2>/dev/null || echo 0)"
modinfo "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -E 'vermagic|^name'
ls -la /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko
