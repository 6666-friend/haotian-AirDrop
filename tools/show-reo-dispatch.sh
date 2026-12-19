#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
echo "=== 2240-2340"
sed -n '2240,2340p' "$F"
echo
echo "=== callers of dp_rx_pn_error_handle"
grep -n 'dp_rx_pn_error_handle' "$F"
