#!/usr/bin/env bash
F=$HOME/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c
sed -n '1490,1600p' "$F"
