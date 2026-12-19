#!/usr/bin/env bash
set -u
SUPER="$HOME/build/superproject"
cd "$SUPER" || exit 1

probe() {
  local br=$1 name=${1#common-android15-6.6-} csha sub
  for i in 1 2 3; do git fetch -q --depth 1 origin "$br" >/dev/null 2>&1 && break; sleep 3; done
  csha=$(git ls-tree FETCH_HEAD common 2>/dev/null | awk '{print $3}')
  [ -z "$csha" ] && { echo "$name FETCH-FAILED"; return 1; }
  sub=$(curl -sS -m 30 "https://android.googlesource.com/kernel/common/+/$csha/Makefile?format=TEXT" 2>/dev/null \
        | base64 -d 2>/dev/null | awk -F'= *' '/^SUBLEVEL/{gsub(/ /,"",$2);print $2}' | head -1)
  printf '%-10s sublevel=%-4s common=%s\n' "$name" "${sub:-?}" "${csha:0:12}"
  echo "$csha" > "/tmp/csha-$name"
}

probe common-android15-6.6-2024-11
probe common-android15-6.6-2024-12
probe common-android15-6.6-2025-01

echo
echo "=== build.config.constants of 2024-12 (KMI evidence) ==="
c=$(cat /tmp/csha-2024-12 2>/dev/null)
if [ -n "${c:-}" ]; then
  curl -sS -m 30 "https://android.googlesource.com/kernel/common/+/$c/build.config.constants?format=TEXT" 2>/dev/null | base64 -d 2>/dev/null | head -40
fi
