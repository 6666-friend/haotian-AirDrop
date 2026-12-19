#!/usr/bin/env bash
set -u
S="$HOME/build/soc-repo"
echo "=== soc-repo: Kleaf assets ==="
for f in BUILD.bazel WORKSPACE.bazel MODULE.bazel .bazelrc; do
  [ -e "$S/$f" ] && echo "present: $f" || echo "absent : $f"
done
echo
echo "=== BUILD.bazel files count ==="
find "$S" -maxdepth 3 -name 'BUILD.bazel' 2>/dev/null | head -20
echo "total: $(find "$S" -name 'BUILD.bazel' 2>/dev/null | wc -l)"
echo
echo "=== base_kernel / all_headers targets ==="
grep -rn 'sun_base_kernel\|all_headers\|hwid_headers\|_base_kernel' "$S"/BUILD.bazel "$S"/*.bzl 2>/dev/null | head -20
echo
echo "=== does xiaomi-kernel.patch look already applied? probe 2 signatures ==="
grep -c 'BUILD.bazel' "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" 2>/dev/null
grep -E '^\+\+\+ ' "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" 2>/dev/null | head -15
echo "..."
grep -E '^\+\+\+ ' "$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch" 2>/dev/null | wc -l
