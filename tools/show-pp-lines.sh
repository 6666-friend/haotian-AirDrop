#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/be/dp_be_tx.c
grep -n '^#' "$F" | awk -F: '$1>=1500 && $1<=1900'
