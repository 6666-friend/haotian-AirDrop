#!/usr/bin/env bash
# Enable CONFIG_NL80211_TESTMODE so that struct cfg80211_ops has the same
# layout as the device's cfg80211.ko (which was built with this option on).
# Without it, every callback after rfkill_poll is off by two pointers.
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

cp -n "$OUT/.config" "$OUT/.config.bak-pre-testmode" || true

echo "=== before"
grep -E 'NL80211_TESTMODE|QCA_CLD_WLAN|ARM_SMMU=|CFG80211=|MAC80211=' "$OUT/.config"

"$G/scripts/config" --file "$OUT/.config" -e NL80211_TESTMODE

echo "=== re-sync (olddefconfig)"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 olddefconfig 2>&1 | tail -5

echo "=== after"
grep -E 'NL80211_TESTMODE|QCA_CLD_WLAN|ARM_SMMU=|^CONFIG_CFG80211=|^CONFIG_MAC80211=|DEBUG_INFO_BTF' "$OUT/.config"
echo
echo "=== autoconf.h"
grep -n 'NL80211_TESTMODE' "$OUT/include/generated/autoconf.h" "$OUT/include/config/auto.conf" || echo "  MISSING in generated headers"
