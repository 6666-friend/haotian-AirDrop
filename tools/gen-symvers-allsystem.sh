#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
TAR=/mnt/g/airdrop/artifacts/device/allmods.tar
DIR="$HOME/build/allmods"
OUT="$HOME/build/stock-abi"
mkdir -p "$OUT"

if [ ! -d "$DIR" ]; then
  mkdir -p "$DIR"
  echo "extracting $TAR ..."
  tar xf "$TAR" -C "$DIR"
fi
echo "modules: $(ls "$DIR"/*.ko 2>/dev/null | wc -l)"
du -sh "$DIR"

export OBJCOPY="$CL/llvm-objcopy"

echo
echo "=== union of __versions across all vendor modules ==="
python3 /mnt/g/airdrop/m1-stub/make-stock-abi.py "$DIR"/*.ko \
  -o "$OUT/combined-all.symvers" --stats 2>&1 | tail -8

echo
wc -l "$OUT/combined-all.symvers"
echo "=== previously missing 4 ==="
for s in wireless_send_event dev_open capable __dynamic_pr_debug; do
  line=$(grep -P "\t${s}\t" "$OUT/combined-all.symvers" | head -1)
  printf '%-24s %s\n' "$s" "${line:-MISSING}"
done
