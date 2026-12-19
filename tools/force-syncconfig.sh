#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== mtimes"
ls -la --time-style=+%H:%M:%S "$OUT/.config" "$OUT/include/config/auto.conf" "$OUT/include/generated/autoconf.h"

echo "=== force syncconfig"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 syncconfig 2>&1 | tail -8

echo "=== mtimes after"
ls -la --time-style=+%H:%M:%S "$OUT/.config" "$OUT/include/config/auto.conf" "$OUT/include/generated/autoconf.h"

echo "=== greps"
grep -n 'NL80211_TESTMODE' "$OUT/include/config/auto.conf" || echo "  not in auto.conf"
grep -n 'NL80211_TESTMODE' "$OUT/include/generated/autoconf.h" || echo "  not in autoconf.h"
