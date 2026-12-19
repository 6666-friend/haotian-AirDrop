#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
FRAG="$HOME/build/fragments"
export PATH="$CL:$PATH"
export LOCALVERSION=
mkdir -p "$FRAG"

cat > "$FRAG/10-mac80211.fragment" <<'EOF'
CONFIG_CFG80211=m
CONFIG_MAC80211=m
CONFIG_MAC80211_MESH=y
CONFIG_RFKILL=y
EOF

cd "$G"
echo "=== merge mac80211 config ==="
"$G/scripts/kconfig/merge_config.sh" -m -O "$OUT" "$OUT/.config" "$FRAG/10-mac80211.fragment" 2>&1 | tail -4
make -s O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -5
make -s O="$OUT" ARCH=arm64 LLVM=1 prepare 2>&1 | tail -5

echo "=== verify ==="
grep -E '^CONFIG_(MAC80211|CFG80211)=' "$OUT/.config"

echo
echo "=== build modules ==="
make O="$OUT" ARCH=arm64 LLVM=1 -j"$(nproc)" modules 2>&1 | tail -8

echo
echo "=== results ==="
ls -la "$OUT/net/mac80211/mac80211.ko" "$OUT/net/wireless/cfg80211.ko" 2>/dev/null || true
wc -l "$OUT/Module.symvers" 2>/dev/null || true
grep -c 'ieee80211_register_hw' "$OUT/Module.symvers" 2>/dev/null || echo "0 (mac80211 exports missing)"
