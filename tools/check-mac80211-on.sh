#!/usr/bin/env bash
set -u
for d in out-gki out-vmlinux; do
  echo "--- $d"
  grep -E '^CONFIG_(MAC80211|CFG80211|RFKILL)=' "$HOME/build/$d/.config" 2>/dev/null || echo "  (none set)"
  ls -la "$HOME/build/$d/net/mac80211/mac80211.ko" 2>/dev/null || echo "  no mac80211.ko"
done
