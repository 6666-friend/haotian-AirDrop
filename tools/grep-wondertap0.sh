#!/usr/bin/env bash
cd $HOME/build/miairdrop-ref || exit 1
echo "=== wondertap0 references in the reference userspace/kernel"
grep -rn "wondertap0" --include=*.c --include=*.h --include=*.cpp . | head -10
echo
echo "=== netdev / vdev names inside the wonder kernel module"
grep -rn 'VDEV_NAME\|"wondertap\|netdev_name\|name\[IFNAMSIZ\]' \
  $HOME/build/wonder-6.6/core.h \
  $HOME/build/wonder-6.6/wondertap.c \
  $HOME/build/wonder-6.6/mac80211.c | head -15
