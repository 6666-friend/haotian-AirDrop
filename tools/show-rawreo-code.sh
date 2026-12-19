#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== wonder refs in dp_rx_err.c"
grep -n 'wonder\|passthru' qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c | head -30
echo
echo "=== 1990-2060"
sed -n '1990,2060p' qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c
