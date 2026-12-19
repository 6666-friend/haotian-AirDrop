#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
F=$(grep -rl 'wt_wire_services' --include=*.c . | head -1)
echo "file=$F"
grep -rn 'wt_wire_services\|WT_EVENT_SERVICES' --include=*.c --include=*.h . | head -10
echo
grep -n -B5 -A40 'wt_wire_services' "$F" | head -80
