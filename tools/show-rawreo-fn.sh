#!/usr/bin/env bash
F=$HOME/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
sed -n '1880,1995p' "$F"
