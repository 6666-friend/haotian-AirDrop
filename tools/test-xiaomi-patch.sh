#!/usr/bin/env bash
set -u
S="$HOME/build/soc-repo"
echo "=== soc-repo/BUILD.bazel: key targets ==="
grep -n 'name = ' "$S/BUILD.bazel" 2>/dev/null | grep -E 'base_kernel|kernel_build|_base_' | head -20
echo "--- any base_kernel mention:"
grep -c 'base_kernel' "$S/BUILD.bazel" 2>/dev/null
echo "--- header size: $(wc -l < "$S/BUILD.bazel" 2>/dev/null) lines"
echo "--- sun_ targets:"
grep -n '"sun' "$S/BUILD.bazel" 2>/dev/null | head -10
echo "--- tv / variant definitions:"
grep -n 'sun_perf\|sun_perf_defconfig\|tv\b' "$S/BUILD.bazel" 2>/dev/null | head -10

echo
echo "=== kleaf-scripts present? ==="
ls "$S/kleaf-scripts" 2>/dev/null || echo "(absent)"

echo
echo "=== test-apply xiaomi-kernel.patch to pristine dada ==="
P="$HOME/build/dada-pristine"
rm -rf "$P"; mkdir -p "$P"
tar xzf "$HOME/build/soc-dada.tar.gz" -C "$P" --strip-components=1 2>/dev/null || { echo "extract failed"; exit 1; }
cd "$P"
git init -q . && git add -A -f >/dev/null 2>&1 && git -c user.email=a@b -c user.name=a commit -qm base >/dev/null 2>&1
echo "pristine ready: $(du -sh . | cut -f1)"
echo "--- apply --check:"
git apply --check --verbose "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" 2>&1 | tail -25
echo "rc=$?"
