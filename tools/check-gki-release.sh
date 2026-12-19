#!/usr/bin/env bash
set -u
echo "=== dada-v-oss Makefile (Xiaomi 15 platform OSS) ==="
curl -sS -m 30 https://raw.githubusercontent.com/MiCode/Xiaomi_Kernel_OpenSource/dada-v-oss/Makefile 2>&1 | head -8
echo
echo "=== soc-dada tarball provenance ==="
tar tzf "$HOME/build/soc-dada.tar.gz" 2>/dev/null | head -3
echo "--- top-level dir name:"
tar tzf "$HOME/build/soc-dada.tar.gz" 2>/dev/null | head -1
echo
echo "=== superproject: does it have common/ ? ==="
cd "$HOME/build/superproject"
ls -d common 2>/dev/null && { echo "common exists"; grep -m1 -E '^(VERSION|PATCHLEVEL|SUBLEVEL)' common/Makefile 2>/dev/null; head -6 common/Makefile 2>/dev/null; } || echo "(no common/)"
echo
echo "=== superproject gitlinks of interest ==="
git ls-tree HEAD | grep -E 'common|soc-repo|prebuilts/clang|prebuilts/rust'
echo
echo "=== out-sun kernel release ==="
cat "$HOME/build/out-sun/include/config/kernel.release" 2>/dev/null || echo "(none)"
grep -E 'CONFIG_LOCALVERSION' "$HOME/build/out-sun/.config" 2>/dev/null
echo
echo "=== GKI releases on googlesource (kernel/common tags, 2025) ==="
timeout 90 git ls-remote --tags https://android.googlesource.com/kernel/common 2>/dev/null | grep -E 'android15-6\.6-2025-(0[6-9]|1[0-2])$' | sort -k2 | head -30
