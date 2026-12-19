#!/usr/bin/env bash
set -u
PATCH="$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch"
P="$HOME/build/dada-pristine"
SPLIT="$HOME/build/logs/patch-split"
rm -rf "$SPLIT"; mkdir -p "$SPLIT"

# split into one file per diff
awk -v out="$SPLIT" '
  /^diff --git /{
    if (f) close(f)
    n++
    match($0, /b\/[^ ]+/); name=substr($0, RSTART+2, RLENGTH-2)
    gsub(/[\/]/, "__", name)
    f=sprintf("%s/%03d_%s.patch", out, n, name)
    print > f
    next
  }
  f { print > f }
' "$PATCH"

cd "$P" || exit 1
pass=0; fail=0
printf '%-6s %s\n' "RESULT" "FILE"
for f in "$SPLIT"/*.patch; do
  target=$(grep -m1 '^diff --git ' "$f" | sed -E 's|.* b/([^ ]+)$|\1|')
  if git apply --check "$f" >/dev/null 2>&1; then
    printf '%-6s %s\n' "OK" "$target"; pass=$((pass+1))
  else
    printf '%-6s %s\n' "FAIL" "$target"; fail=$((fail+1))
  fi
done
echo
echo "TOTAL ok=$pass fail=$fail"
