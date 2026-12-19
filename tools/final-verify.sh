#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO_OUT="$HOME/build/ko-out"

echo "=== rebuild wonder under the final config ==="
bash /mnt/g/airdrop/tools/build-wonder.sh 2>&1 | tail -8

echo
echo "=== final artefacts ==="
for k in qca_cld3_peach_v2 wonder; do
  f="$KO_OUT/$k.ko"
  [ -f "$f" ] || { echo "$k MISSING"; continue; }
  printf '=== %s ===\n' "$k"
  ls -la "$f" | awk '{printf "  size: %.1f MB\n", $5/1048576}'
  modinfo "$f" 2>/dev/null | grep -E 'vermagic|^name|^depends|^license' | sed 's/^/  /'
  TMP=$(mktemp)
  "$CL/llvm-objcopy" --dump-section __versions="$TMP" "$f" 2>/dev/null
  SZ=$(stat -c%s "$TMP" 2>/dev/null || echo 0)
  echo "  __versions: $((SZ/64)) entries"
  rm -f "$TMP"
done

echo
echo "=== copy to Windows workspace ==="
mkdir -p /mnt/g/airdrop/artifacts/build
cp "$KO_OUT/qca_cld3_peach_v2.ko" "$KO_OUT/wonder.ko" /mnt/g/airdrop/artifacts/build/
ls -la /mnt/g/airdrop/artifacts/build/
