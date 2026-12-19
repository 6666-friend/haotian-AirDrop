#!/usr/bin/env bash
set -u
SUPER="$HOME/build/superproject"
cd "$SUPER" || exit 1

probe() { # $1 = superproject branch
  local br=$1
  echo "=============================================================="
  echo "## superproject branch: $br"
  if ! git fetch -q --depth 1 origin "$br" 2>&1 | tail -2; then echo "  fetch failed"; return 1; fi
  local csha
  csha=$(git ls-tree FETCH_HEAD common | awk '{print $3}')
  echo "  common gitlink: $csha"
  [ -z "$csha" ] && return 1
  echo "  --- Makefile:"
  curl -sS -m 30 "https://android.googlesource.com/kernel/common/+/$csha/Makefile?format=TEXT" 2>/dev/null \
    | base64 -d 2>/dev/null | head -6 | sed 's/^/    /'
  echo "  --- KMI / version constants:"
  for f in build.config.constants build.config.common common/build.config.constants; do
    out=$(curl -sS -m 20 "https://android.googlesource.com/kernel/common/+/$csha/$f?format=TEXT" 2>/dev/null | base64 -d 2>/dev/null)
    if [ -n "$out" ]; then
      echo "    [$f]"
      echo "$out" | grep -i -E 'kmi|LOCALVERSION|BRANCH|VERSION' | head -12 | sed 's/^/      /'
      break
    fi
  done
}

for br in common-android15-6.6-2025-06 common-android15-6.6-2025-09 common-android15-6.6-2025-10; do
  probe "$br"
done
