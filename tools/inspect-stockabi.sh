#!/usr/bin/env bash
set -u
R="$HOME/build/miairdrop-ref"
cd "$R" 2>/dev/null || { echo "NO miairdrop-ref"; exit 1; }
echo "=== ref repo ==="; git log --oneline -1 2>&1 | head -2
echo
echo "=== stock-abi related files ==="
find . -path ./.git -prune -o -iname '*stock*abi*' -print 2>/dev/null | head -20
find . -path ./.git -prune -o -iname '*abi*' -print 2>/dev/null | head -30
echo
echo "=== miairdrop-stock-abi package contents ==="
find . -type d -name 'miairdrop-stock-abi' 2>/dev/null | head -5
for d in $(find . -type d -name 'miairdrop-stock-abi' 2>/dev/null | head -3); do
  echo "--- $d"
  ls -la "$d"
  for f in "$d"/*; do [ -f "$f" ] && { echo "===== $f"; head -60 "$f"; }; done
done
echo
echo "=== scripts mentioning symvers/__versions ==="
grep -rln 'symvers\|__versions\|modversions' --include=*.sh --include=*.py --include=*.bazel --include=BUILD* . 2>/dev/null | head -20
