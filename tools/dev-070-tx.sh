#!/system/bin/sh
echo "=== dmesg PASSTHRU / ADD_STA / station info"
dmesg | grep -aiE 'PASSTHRU|ADD_STA|station_info|set_station|peer' | tail -25
echo
echo "=== dmesg TX related"
dmesg | grep -aiE 'wonder.*tx|raw TX|tx.*wonder|passthru.*tx' | tail -15
