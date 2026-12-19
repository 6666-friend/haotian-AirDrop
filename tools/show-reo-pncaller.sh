#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
sed -n '2400,2500p' "$F"
