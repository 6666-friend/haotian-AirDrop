#!/usr/bin/env bash
set -u
cd "$HOME/build/superproject" || { echo "NO superproject"; exit 1; }

echo "=== stabilise git for TUN ==="
git config --global http.version HTTP/1.1
git config --global http.lowSpeedLimit 1000
git config --global http.lowSpeedTime 120
git config --global http.postBuffer 524288000
git config --global advice.detachedHead false
echo "http.version = $(git config --global --get http.version)"

echo
echo "=== required gitlinks (from superproject HEAD $(git rev-parse --short HEAD)) ==="
git ls-tree HEAD prebuilts/clang/host/linux-x86 prebuilts/rust

echo
echo "=== current submodule state ==="
git submodule status prebuilts/clang/host/linux-x86 prebuilts/rust 2>&1 || true

echo
echo "=== on-disk ==="
for d in prebuilts/clang/host/linux-x86 prebuilts/rust; do
  echo "--- $d"
  if [ -d "$d/.git" ] || [ -f "$d/.git" ]; then
    echo "gitdir present"
    ( cd "$d" && git rev-parse --short HEAD 2>&1 | head -1; git remote -v | head -2 )
  else
    echo "(no .git) contents:"
    ls -A "$d" 2>/dev/null | head -5
  fi
done
