#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-vmlinux"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

mkdir -p "$OUT"
cd "$G"

if [ ! -f "$OUT/.config" ]; then
  echo "=== pristine gki_defconfig ==="
  make -s O="$OUT" ARCH=arm64 LLVM=1 gki_defconfig 2>&1 | tail -3
  cat > /tmp/lv.fragment <<'EOF'
# CONFIG_LOCALVERSION_AUTO is not set
EOF
  "$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" /tmp/lv.fragment >/dev/null 2>&1
  make -s O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -3
fi

echo "=== build vmlinux (this produces vmlinux.symvers) ==="
make O="$OUT" ARCH=arm64 LLVM=1 -j"$(nproc)" vmlinux 2>&1 | tail -25

echo
echo "=== symvers result ==="
ls -la "$OUT/vmlinux.symvers" 2>/dev/null || echo "(no vmlinux.symvers)"
wc -l "$OUT/vmlinux.symvers" 2>/dev/null || true
