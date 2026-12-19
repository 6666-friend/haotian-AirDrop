#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
FRAG="$HOME/build/fragments"
mkdir -p "$FRAG"

export PATH="$CL:$PATH"
echo "clang: $(command -v clang)"; clang --version | head -1

# our fragments
cat > "$FRAG/00-haotian-localversion.fragment" <<'EOF'
CONFIG_LOCALVERSION="-android15-8-4k"
# CONFIG_LOCALVERSION_AUTO is not set
EOF

cat > "$FRAG/99-qcacld-module.fragment" <<'EOF'
CONFIG_QCA_CLD_WLAN=m
CONFIG_PEACH_V2=y
EOF

cd "$G"
echo "=== step 1: gki_defconfig ==="
make -s O="$OUT" ARCH=arm64 LLVM=1 gki_defconfig 2>&1 | tail -5

echo "=== step 2: merge fragments ==="
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" \
  "$OUT/.config" \
  "$Q/configs/sun_gki_peach-v2_defconfig" \
  "$Q/configs/sun_consolidate_peach-v2_defconfig" \
  "$FRAG/00-haotian-localversion.fragment" \
  "$FRAG/99-qcacld-module.fragment" 2>&1 | tail -15

echo "=== step 3: olddefconfig ==="
make -s O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -10

echo "=== step 4: key config values ==="
grep -E '^CONFIG_LOCALVERSION|^CONFIG_QCA_CLD_WLAN|^CONFIG_LTO|^CONFIG_MODULES=|^CONFIG_MODVERSIONS|^CONFIG_MODULE_SIG|^CONFIG_ARM64_4K_PAGES|^CONFIG_DEBUG_INFO' "$OUT/.config" || true

echo "=== step 5: modules_prepare ==="
make O="$OUT" ARCH=arm64 LLVM=1 modules_prepare 2>&1 | tail -25

echo "=== kernel release ==="
cat "$OUT/include/config/kernel.release" 2>/dev/null || echo "(missing)"
