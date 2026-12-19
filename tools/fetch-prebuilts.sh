#!/usr/bin/env bash
# Fetch the two missing Kleaf prebuilts into ~/build/superproject.
# Multi-strategy with retries; TUN proxy is known to occasionally reset TLS.
set -u

BASE="$HOME/build/superproject"
LOGDIR="$HOME/build/logs"
mkdir -p "$LOGDIR"

CLANG_SHA=62dc563017359bca29c4a08f5f27d8ecae763462
RUST_SHA=442511af884f074018466f85b4daadd4b0ac0050

GS=https://android.googlesource.com/platform
TUNA=https://mirrors.tuna.tsinghua.edu.cn/git/AOSP

try_fetch_sha() { # $1=sha $2=url
  local sha=$1 url=$2 i
  for i in 1 2 3; do
    echo "    [fetch-by-sha] attempt $i"
    if git fetch --depth 1 --progress origin "$sha" 2>&1 | tail -5; then
      return 0
    fi
    echo "    [fetch-by-sha] attempt $i failed, retrying in 5s"
    sleep 5
  done
  return 1
}

fetch_one() { # $1=path $2=sha $3=gs-url
  local path=$1 sha=$2 gsurl=$3
  echo "=============================================================="
  echo "## $path"
  echo "## wanted $sha"
  echo "=============================================================="
  cd "$BASE/$path" || { echo "!! cannot cd"; return 1; }
  echo "-- existing objects: $(du -sh .git 2>/dev/null | cut -f1)"

  echo "-- strategy 1: googlesource fetch-by-SHA"
  git remote set-url origin "$gsurl"
  if try_fetch_sha "$sha" "$gsurl" && git checkout -q FETCH_HEAD 2>&1; then
    echo ">> OK via googlesource fetch-by-sha"
    git log --oneline -1
    return 0
  fi

  echo "-- strategy 2: googlesource blobless branch fetch, then checkout $sha"
  if git fetch --filter=blob:none --progress origin main-kernel-build-2024 2>&1 | tail -5; then
    if git checkout -q "$sha" 2>&1; then
      echo ">> OK via blobless branch fetch"
      git log --oneline -1
      return 0
    fi
    echo "   commit $sha not reachable from branch tip"
  fi

  echo "-- strategy 3: TUNA mirror fetch-by-SHA"
  git remote set-url origin "$TUNA/$path"
  if try_fetch_sha "$sha" "$TUNA/$path" && git checkout -q FETCH_HEAD 2>&1; then
    echo ">> OK via TUNA fetch-by-sha"
    git log --oneline -1
    return 0
  fi

  echo "-- strategy 4: TUNA blobless branch fetch, then checkout"
  if git fetch --filter=blob:none --progress origin main-kernel-build-2024 2>&1 | tail -5; then
    if git checkout -q "$sha" 2>&1; then
      echo ">> OK via TUNA blobless"
      git log --oneline -1
      return 0
    fi
  fi

  git remote set-url origin "$gsurl"
  echo "!! ALL STRATEGIES FAILED for $path"
  return 1
}

echo "start: $(date)"
echo "git http.version = $(git config --global --get http.version)"

RC=0
fetch_one prebuilts/clang/host/linux-x86 "$CLANG_SHA" "$GS/prebuilts/clang/host/linux-x86" || RC=1
fetch_one prebuilts/rust              "$RUST_SHA"  "$GS/prebuilts/rust"              || RC=$((RC+1))

echo
echo "=============================================================="
echo "summary $(date)"
cd "$BASE"
git submodule status prebuilts/clang/host/linux-x86 prebuilts/rust 2>&1
du -sh prebuilts/clang/host/linux-x86 prebuilts/rust 2>/dev/null
echo "rc=$RC"
exit "$RC"
