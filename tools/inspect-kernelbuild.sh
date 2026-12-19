#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== kernel_build / soc-repo / common refs in wlan_qcacld3_modules.bzl ==="
grep -n 'kernel_build\|//soc-repo\|//common\|ddk_module\|kernel_deps' "$W/wlan_qcacld3_modules.bzl" | head -40
echo
echo "=== target_variants.bzl (soc-repo tv naming) ==="
head -60 "$W/target_variants.bzl"
echo
echo "=== BUILD.bazel of qcacld-3.0 (head) ==="
head -50 "$W/BUILD.bazel" 2>/dev/null
echo
echo "=== superproject submodule state ==="
cd "$HOME/build/superproject"
for m in common build/kernel soc-repo vendor/qcom/opensource/wlan; do
  printf '%-28s ' "$m"
  if [ -d "$m" ] && [ -n "$(ls -A "$m" 2>/dev/null)" ]; then
    echo "populated ($(du -sh "$m" 2>/dev/null | cut -f1))"
  else
    echo "EMPTY/absent"
  fi
done
echo
echo "=== build/ dir in superproject ==="
ls build 2>/dev/null | head
