#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
echo "=== .gnu.linkonce.this_module size (== sizeof(struct module) at build time) ==="
for f in \
  /mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko \
  /mnt/g/airdrop/artifacts/device/stko/cnss2.ko \
  /mnt/g/airdrop/artifacts/device/stko/mac80211.ko \
  "$HOME/build/probe-mod/probe57.ko" \
  "$HOME/build/artifacts-nonexistent.ko"
do
  [ -f "$f" ] || continue
  sz=$("$CL/llvm-readelf" -SW "$f" 2>/dev/null | awk '/\.gnu\.linkonce\.this_module/ {print $6; exit}')
  printf '%-56s %s\n' "$(basename "$f")" "${sz:-?}"
done

echo
echo "=== our modules built on 6.6.57 ==="
for f in "$HOME/build/ko-out/qca_cld3_peach_v2.ko" "$HOME/build/ko-out/wonder.ko"; do
  [ -f "$f" ] || continue
  sz=$("$CL/llvm-readelf" -SW "$f" 2>/dev/null | awk '/\.gnu\.linkonce\.this_module/ {print $6; exit}')
  printf '%-56s %s\n' "$(basename "$f") (6.6.57)" "${sz:-?}"
done

echo
echo "=== and on 6.6.118 ==="
for f in "$HOME/build/ko-out-6118/qca_cld3_peach_v2.ko" "$HOME/build/ko-out-6118/wonder.ko"; do
  [ -f "$f" ] || continue
  sz=$("$CL/llvm-readelf" -SW "$f" 2>/dev/null | awk '/\.gnu\.linkonce\.this_module/ {print $6; exit}')
  printf '%-56s %s\n' "$(basename "$f") (6.6.118)" "${sz:-?}"
done
