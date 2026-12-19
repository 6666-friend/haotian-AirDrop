#!/usr/bin/env bash
set -u
SUPER="$HOME/build/superproject"
cd "$SUPER" || exit 1

get_text() { # $1=url  (retry 3x)
  local i out
  for i in 1 2 3; do
    out=$(curl -sS -m 30 "$1" 2>/dev/null | base64 -d 2>/dev/null)
    [ -n "$out" ] && { printf '%s' "$out"; return 0; }
    sleep 2
  done
  return 1
}

probe() { # $1 = branch
  local br=$1 name=${1#common-android15-6.6-} csha sub kmi
  for i in 1 2 3; do
    git fetch -q --depth 1 origin "$br" >/dev/null 2>&1 && break
    sleep 3
  done
  csha=$(git ls-tree FETCH_HEAD common 2>/dev/null | awk '{print $3}')
  if [ -z "$csha" ]; then echo "$name  FETCH-FAILED"; return 1; fi
  local mk
  mk=$(get_text "https://android.googlesource.com/kernel/common/+/$csha/Makefile?format=TEXT")
  sub=$(printf '%s' "$mk" | awk -F'= *' '/^SUBLEVEL/{gsub(/ /,"",$2);print $2}' | head -1)
  local const
  const=$(get_text "https://android.googlesource.com/kernel/common/+/$csha/build.config.constants")
  kmi=$(printf '%s' "$const" | awk -F= '/KMI_GENERATION/{gsub(/ /,"",$2);print $2}' | head -1)
  printf '%-10s sublevel=%-4s KMI_GENERATION=%-4s common=%s\n' "$name" "${sub:-?}" "${kmi:-?}" "${csha:0:12}"
}

for br in \
  common-android15-6.6-2025-01 \
  common-android15-6.6-2025-02 \
  common-android15-6.6-2025-03 \
  common-android15-6.6-2025-04 \
  common-android15-6.6-2025-05
do
  probe "$br"
done
