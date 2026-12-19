#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
grep -rn 'Wonder raw REO RX\|Wonder TX trace' --include=*.c . | head -10
