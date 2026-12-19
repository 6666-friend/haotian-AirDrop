#!/usr/bin/env bash
# Resolve the GKI source tree matching the device kernel (6.6.118 -> superproject 2026-01)
set -u
SUPER="$HOME/build/superproject"
FINDING_BRANCH="common-android15-6.6-2026-01"

cd "$SUPER" || exit 1
echo "=== fetch superproject branch $FINDING_BRANCH ==="
for i in 1 2 3; do
  git fetch -q --depth 1 origin "$FINDING_BRANCH" >/dev/null 2>&1 && break
  sleep 3
done
SHA=$(git ls-tree FETCH_HEAD common | awk '{print $3}')
echo "common gitlink: $SHA"
[ -z "$SHA" ] && { echo "FAILED"; exit 1; }

echo "=== verify sublevel at that commit ==="
curl -sS -m 30 "https://android.googlesource.com/kernel/common/+/$SHA/Makefile?format=TEXT" 2>/dev/null \
  | base64 -d 2>/dev/null | head -6
