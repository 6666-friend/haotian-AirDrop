#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== message"
grep -rn 'AMPDU/RA cap unsupported' . | head -5
echo
F=$(grep -rl 'AMPDU/RA cap unsupported' . | head -1)
echo "file=$F"
grep -n -B40 -A30 'AMPDU/RA cap unsupported' "$F" | head -110
