#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c
grep -n 'set_freq\|set_channel\|bandwidth' "$F" | head -30
