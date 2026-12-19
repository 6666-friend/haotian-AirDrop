#!/usr/bin/env bash
set -u
cd "$HOME/build/gki-6.6.118" || exit 1
for c in bc807ab2c5a8 b9cc6ec16bc8; do
  echo "=== try $c ==="
  timeout 90 git fetch --depth 1 origin "$c" 2>&1 | tail -3
  git cat-file -t "$c" 2>/dev/null && echo "  -> FETCHED" || echo "  -> not available"
done
echo
echo "=== also try ls-remote for a full 40-char sha guess is impossible; check branch tips ==="
timeout 60 git ls-remote --heads origin 2>/dev/null | grep -E 'android15-6\.6$' | head -3
