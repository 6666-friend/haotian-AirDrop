#!/usr/bin/env bash
set -u
REPO=MiCode/Xiaomi_Kernel_OpenSource
RAW=https://raw.githubusercontent.com/$REPO

echo "=== candidate branches (v-oss / u-oss) ==="
branches=$(timeout 90 git ls-remote --heads https://github.com/$REPO 2>/dev/null \
  | sed -E 's|.*refs/heads/||' | grep -E -- '-(v|u)-oss$' | sort)
echo "$branches" | wc -l
echo

printf '%-24s %-6s %-8s %s\n' BRANCH VER KLEAF SUBLEVEL
for b in $branches; do
  mk=$(curl -sS -m 15 "$RAW/$b/Makefile" 2>/dev/null)
  if [ -z "$mk" ]; then printf '%-24s %-6s %-8s %s\n' "$b" "-" "-" "(no Makefile)"; continue; fi
  sub=$(printf '%s' "$mk" | awk -F'= *' '/^SUBLEVEL/{gsub(/ /,"",$2);print $2}' | head -1)
  pat=$(printf '%s' "$mk" | awk -F'= *' '/^PATCHLEVEL/{gsub(/ /,"",$2);print $2}' | head -1)
  code=$(curl -sS -m 15 -o /dev/null -w '%{http_code}' "$RAW/$b/kleaf-scripts/modules_register.bzl" 2>/dev/null)
  if [ "$code" = "200" ]; then kleaf=YES; else kleaf=no; fi
  printf '%-24s %-6s %-8s %s\n' "$b" "6.$pat" "$kleaf" "$sub"
done
