#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
grep -n 'dp_rx_msdus_drop' "$F" | head -5
N=$(grep -n '^dp_rx_msdus_drop\|dp_rx_msdus_drop(struct' "$F" | head -1 | cut -d: -f1)
echo "def line=$N"
sed -n "$((N-30)),$((N+110))p" "$F"
