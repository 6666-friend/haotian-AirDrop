#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
sed -n '408,480p' "$F"
echo "=== dp_rx_reinject / reinject helper names"
grep -n 'reinject\|re_inject\|reroute' "$F" | head -20
