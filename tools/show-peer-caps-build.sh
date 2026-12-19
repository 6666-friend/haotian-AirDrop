#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
F=$(grep -rl 'wt_peer_caps_build' --include=*.c . | head -1)
echo "F=$F"
grep -n -A80 'wt_peer_caps_build' "$F" | head -110
