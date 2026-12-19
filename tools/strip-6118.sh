#!/usr/bin/env bash
set -eu
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
OUT="$HOME/build/ko-out-6118"
mkdir -p "$OUT" /mnt/g/airdrop/artifacts/build-6118

strip_one() {
  local src=$1 name=$2
  cp "$src" "$OUT/$name.ko.debug"
  "$CL/llvm-strip" --strip-debug "$OUT/$name.ko.debug" -o "$OUT/$name.ko"
  cp "$OUT/$name.ko" /mnt/g/airdrop/artifacts/build-6118/
  printf '%-24s %6.1f MB\n' "$name" "$(stat -c%s "$OUT/$name.ko" | awk '{print $1/1048576}')"
  modinfo "$OUT/$name.ko" | grep -E 'vermagic|^name|^depends' | sed 's/^/    /'
  local tmp; tmp=$(mktemp)
  "$CL/llvm-objcopy" --dump-section __versions="$tmp" "$OUT/$name.ko" 2>/dev/null
  echo "    __versions: $(( $(stat -c%s "$tmp") / 64 )) entries"
  rm -f "$tmp"
}

echo "=== strip ==="
strip_one "$HOME/build/wlan-popsicle/qcacld-3.0/qca_cld3_peach_v2.ko" qca_cld3_peach_v2
strip_one "$HOME/build/wonder-6.6/wonder.ko" wonder

echo
ls -la /mnt/g/airdrop/artifacts/build-6118/
