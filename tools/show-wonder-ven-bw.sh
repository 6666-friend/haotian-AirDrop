#!/usr/bin/env bash
F=/home/<user>/build/wonder-6.6/nl80211_ven_cmd.c
grep -n 'BW_80\|bandwidth\|set_channel\|CHANNEL_BW' "$F" | head -40
