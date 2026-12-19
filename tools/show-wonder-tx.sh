#!/usr/bin/env bash
F=/home/<user>/build/wonder-6.6/mac80211.c
echo "=== tx-related symbols"
grep -n 'tx\|xmit' "$F" | head -40
