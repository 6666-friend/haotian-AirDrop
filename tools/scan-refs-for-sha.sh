#!/usr/bin/env bash
set -u
cd "$HOME/build/gki-6.6.118" || exit 1
echo "=== scan all refs for the two short SHAs ==="
timeout 180 git ls-remote origin 2>/dev/null > /tmp/refs.txt
wc -l < /tmp/refs.txt
for p in bc807ab2c5a8 b9cc6ec16bc8; do
  echo "--- $p"
  grep -i "^$p" /tmp/refs.txt | head -5 || echo "  (no ref starts with this)"
done

echo
echo "=== also: any tag containing it in the name? ==="
grep -i 'bc807ab\|b9cc6ec' /tmp/refs.txt | head -5 || echo "  (none)"
