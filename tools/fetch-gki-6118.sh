#!/usr/bin/env bash
# Fetch the GKI tree that matches the running device kernel (6.6.118)
set -u
DEST="$HOME/build/gki-6.6.118"
SHA=24d9792f8383eced99833d0808cadb4b48592201

if [ ! -d "$DEST/.git" ]; then
  mkdir -p "$DEST"
  git -C "$DEST" init -q
  git -C "$DEST" remote add origin https://android.googlesource.com/kernel/common
fi

echo "=== fetching $SHA (shallow) ==="
ok=0
for i in 1 2 3 4; do
  echo "-- attempt $i"
  if git -C "$DEST" fetch --depth 1 --progress origin "$SHA" 2>&1 | tail -2; then ok=1; break; fi
  sleep 5
done
[ "$ok" = 1 ] || { echo "FETCH FAILED"; exit 1; }

git -C "$DEST" -c advice.detachedHead=false checkout -q FETCH_HEAD || exit 1
echo
echo "=== result ==="
git -C "$DEST" log --oneline -1
head -6 "$DEST/Makefile"
du -sh "$DEST"
