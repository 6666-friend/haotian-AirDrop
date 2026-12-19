#!/usr/bin/env bash
F=/home/<user>/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
N=$(grep -n 'static uint32_t$' "$F" | awk -F: '$1>700 && $1<900 {print $1}' | head -3)
echo "lines: $N"
grep -n 'dp_rx_pn_error_handle\|dp_wonder_rx_pn_raw' "$F" | head
echo "--- function body"
L=$(grep -n '^dp_rx_pn_error_handle' "$F" | cut -d: -f1)
sed -n "${L},$((L+60))p" "$F"
echo "--- strings in our ko"
strings -a /home/<user>/build/ko-out/qca_cld3_peach_v2.ko | grep -a 'Wonder raw PN RX' | head -2
