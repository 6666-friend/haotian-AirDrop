#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qcacld-3.0/core/wma/src/wma_wonder_station.c
grep -n 'wt_peer_setup_encode' "$F" | head -3
N=$(grep -n 'int wt_peer_setup_encode' "$F" | head -1 | cut -d: -f1)
echo "N=$N"
[ -n "$N" ] && sed -n "${N},$((N+100))p" "$F"
