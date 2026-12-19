#!/usr/bin/env bash
set -u
echo "=== soc-repo kernel version ==="
S="$HOME/build/soc-repo"
if [ -f "$S/Makefile" ]; then
  head -6 "$S/Makefile"
  echo "--- localversion files"
  for f in localversion-*; do :; done
  for f in "$S"/localversion-*; do [ -f "$f" ] && { echo "$f: $(cat "$f")"; }; done 2>/dev/null
  echo "--- .git?"
  [ -d "$S/.git" ] && echo yes || echo "no .git (tarball extract)"
else
  echo "no Makefile"
fi
echo
echo "=== superproject kernel version (what Kleaf will build) ==="
grep -m1 -E '^(VERSION|PATCHLEVEL|SUBLEVEL)' "$HOME/build/superproject/Makefile" 2>/dev/null
head -6 "$HOME/build/superproject/Makefile" 2>/dev/null
echo
echo "=== any haotian/15pro source tarballs on disk ==="
find "$HOME/build" -maxdepth 2 -iname '*.tar*' -o -maxdepth 2 -iname '*.zip' 2>/dev/null | head -20
ls -la "$HOME/build" | head -20
echo
echo "=== soc-repo defconfig / arch configs ==="
ls "$S/arch/arm64/configs/" 2>/dev/null | grep -i -E 'sun|peach|haotian|vendor' | head -20
