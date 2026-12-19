#!/usr/bin/env bash
set -u
REPO=MiCode/Xiaomi_Kernel_OpenSource
RAW=https://raw.githubusercontent.com/$REPO

echo "=== all -w-oss branches: version + kleaf scaffolding ==="
branches=$(timeout 120 git ls-remote --heads https://github.com/$REPO 2>/dev/null \
  | sed -E 's|.*refs/heads/||' | grep -E -- '-w-oss$' | sort)
echo "count: $(echo "$branches" | wc -l)"
echo
printf '%-26s %-9s %-7s %s\n' BRANCH VERSION KLEAF SUBLEVEL
for b in $branches; do
  mk=$(curl -sS -m 20 "$RAW/$b/Makefile" 2>/dev/null)
  p=$(printf '%s' "$mk" | awk -F'= *' '/^PATCHLEVEL/{gsub(/ /,"",$2);print $2}' | head -1)
  s=$(printf '%s' "$mk" | awk -F'= *' '/^SUBLEVEL/{gsub(/ /,"",$2);print $2}' | head -1)
  code=$(curl -sS -m 20 -o /dev/null -w '%{http_code}' "$RAW/$b/kleaf-scripts/modules_register.bzl" 2>/dev/null)
  [ "$code" = "200" ] && k=YES || k=no
  printf '%-26s %-9s %-7s %s\n' "$b" "6.${p:-?}.${s:-?}" "$k" ""
done
