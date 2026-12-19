#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
sed -n '260,400p' "$F" > /tmp/msdusdrop_full.txt
wc -l /tmp/msdusdrop_full.txt
cat /tmp/msdusdrop_full.txt
