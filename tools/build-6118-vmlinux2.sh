#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
FRAG="$HOME/build/fragments"
LOG="$HOME/build/logs/vmlinux-6118.log"
export PATH="$CL:$PATH"
export LOCALVERSION=

cat > "$FRAG/05-device-build.fragment" <<'EOF'
CONFIG_LOCALVERSION="-android15-8-4k"
# CONFIG_LOCALVERSION_AUTO is not set
# CONFIG_DEBUG_INFO is not set
# CONFIG_DEBUG_INFO_BTF is not set
# CONFIG_DEBUG_INFO_BTF_MODULES is not set
# CONFIG_MODULE_SIG_PROTECT is not set
# CONFIG_TRIM_UNUSED_KSYMS is not set
EOF

echo "=== merge ==="
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" "$FRAG/05-device-build.fragment" 2>&1 | tail -6
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -5
make -s -C "$G" O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -5

echo "=== key config ==="
grep -E '^CONFIG_(MODULE_SIG_PROTECT|TRIM_UNUSED_KSYMS|LOCALVERSION|QCA_CLD_WLAN|MODVERSIONS)=' "$OUT/.config" || true
grep -E '^# CONFIG_(MODULE_SIG_PROTECT|TRIM_UNUSED_KSYMS) is not set' "$OUT/.config" || true
echo "kernel.release = $(cat "$OUT/include/config/kernel.release")"

echo
echo "=== build vmlinux ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 -j"$(nproc)" vmlinux >"$LOG" 2>&1 || {
  echo "FAILED"; grep -n -E 'error:|Error [0-9]|No rule' "$LOG" | head -20; exit 1; }
echo "ok"
ls -la "$OUT/vmlinux.symvers" 2>/dev/null && wc -l "$OUT/vmlinux.symvers"
