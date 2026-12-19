#!/usr/bin/env bash
# Fetch the authoritative GKI 6.6.57 tree (kernel/common at the 2024-12 superproject pin)
set -u
SUPER="$HOME/build/superproject"
DEST="$HOME/build/gki-6.6.57"

cd "$SUPER" || exit 1
echo "=== resolve common SHA for common-android15-6.6-2024-12 ==="
for i in 1 2 3; do
  git fetch -q --depth 1 origin common-android15-6.6-2024-12 >/dev/null 2>&1 && break
  sleep 3
done
SHA=$(git ls-tree FETCH_HEAD common | awk '{print $3}')
echo "common SHA: $SHA"
[ -z "$SHA" ] && { echo "FAILED to resolve"; exit 1; }

if [ ! -d "$DEST/.git" ]; then
  mkdir -p "$DEST"
  git -C "$DEST" init -q
  git -C "$DEST" remote add origin https://android.googlesource.com/kernel/common
fi

echo "=== fetching $SHA (shallow) ==="
ok=0
for i in 1 2 3 4; do
  echo "-- attempt $i"
  if git -C "$DEST" fetch --depth 1 --progress origin "$SHA" 2>&1 | tail -3; then ok=1; break; fi
  sleep 5
done
[ "$ok" = 1 ] || { echo "FETCH FAILED"; exit 1; }

git -C "$DEST" -c advice.detachedHead=false checkout -q FETCH_HEAD || { echo "checkout failed"; exit 1; }
echo
echo "=== result ==="
git -C "$DEST" log --oneline -1
head -6 "$DEST/Makefile"
du -sh "$DEST"
echo "gki_defconfig: $([ -f "$DEST/arch/arm64/configs/gki_defconfig" ] && echo present || echo MISSING)"
