#!/usr/bin/env bash
cd $HOME/build/wlan-popsicle || exit 1
grep -rn 'Wonder raw REO RX\|Wonder TX trace' --include=*.c . | head -10
