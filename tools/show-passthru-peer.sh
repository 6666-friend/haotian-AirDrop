#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qcacld-3.0/core/wma/src/wma_wonder_passthru_peer.c
wc -l "$F"
sed -n '1,240p' "$F"
