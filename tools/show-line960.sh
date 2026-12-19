#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c
awk 'NR>=945 && NR<=975 {printf "%d: %s\n", NR, $0}' "$F"
