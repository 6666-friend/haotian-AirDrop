#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
SYM="$HOME/build/stock-abi/final.symvers"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "symvers: $HOME/build/out-gki/Module.symvers ($(wc -l < "$HOME/build/out-gki/Module.symvers") symbols)"

echo
echo "=== disable BTF/DEBUG_INFO (pahole cannot encode 512-bit ints; not needed to load) ==="
FRAG="$HOME/build/fragments/99-qcacld-module.fragment"
grep -q 'DEBUG_INFO_BTF' "$FRAG" || cat >> "$FRAG" <<'EOF'
# CONFIG_DEBUG_INFO is not set
# CONFIG_DEBUG_INFO_BTF is not set
# CONFIG_DEBUG_INFO_BTF_MODULES is not set
EOF
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" "$FRAG" 2>&1 | tail -3
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -3
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -3
grep -E '^CONFIG_DEBUG_INFO|^CONFIG_QCA_CLD_WLAN' "$OUT/.config" | head -6

echo
echo "=== clean previous modpost output so it relinks ==="
rm -f "$Q/qca_cld3_peach_v2.ko" "$Q/qca_cld3_peach_v2.mod.o" "$Q/qca_cld3_peach_v2.o" \
      "$Q/qca_cld3_peach_v2.mod" "$Q/Module.symvers" "$Q/modules.order" 2>/dev/null

echo "=== build with stock ABI ==="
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
  -j"$(nproc)" modules 2>&1 | tail -40

echo
echo "=== result ==="
KO="$Q/qca_cld3_peach_v2.ko"
if [ -f "$KO" ]; then
  cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
  "$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
    -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
  ls -la "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
  modinfo "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -E 'vermagic|^name|^depends'
  echo "--- undefined symbols remaining:"
  nm -u "$HOME/build/ko-out/qca_cld3_peach_v2.ko" 2>/dev/null | wc -l
else
  echo "NO .ko"
fi
