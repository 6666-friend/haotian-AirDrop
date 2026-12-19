#!/usr/bin/env bash
cd /home/<user>/build/wonder-6.6 || exit 1
echo "=== wonder mac80211.c: chandef/width/chanctx"
grep -n 'chandef\|chanctx\|width\|bandwidth' mac80211.c | head -30
echo "=== vendor set freq callers: wonder_config?"
grep -n 'wonder_config\|ieee80211_ops\|\.config\|\.add_interface\|\.change_interface' mac80211.c | head -20
