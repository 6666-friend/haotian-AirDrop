#!/usr/bin/env bash
set -u
S="$HOME/build/soc-repo"
SPLIT="$HOME/build/logs/patch-split"

echo "=== soc-repo/BUILD.bazel base_kernel mentions ==="
grep -n -C3 'base_kernel' "$S/BUILD.bazel" 2>/dev/null | head -40

echo
echo "=== patch: BUILD.bazel hunk (head 60) ==="
f=$(ls "$SPLIT"/*_BUILD.bazel.patch 2>/dev/null | head -1)
[ -n "$f" ] && head -60 "$f"

echo
echo "=== patch: kleaf-scripts/modules_register.bzl hunk (head 40) ==="
f2=$(ls "$SPLIT"/*modules_register.bzl.patch 2>/dev/null | head -1)
[ -n "$f2" ] && head -40 "$f2"

echo
echo "=== does dada have kleaf-scripts at all? ==="
ls -d "$HOME/build/dada-pristine/kleaf-scripts" 2>/dev/null || echo "(absent in pristine dada)"
ls "$HOME/build/dada-pristine" | grep -i -E 'kleaf|bazel|abi' | head
