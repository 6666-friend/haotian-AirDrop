#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
echo "=== con_ / mode strings"
strings -a "$L" | grep -aiE 'con_|mode' | head -30
echo
echo "=== around DriverTool symbols (neighbour strings)"
strings -a -t d "$L" | grep -aE 'DriverTool|driver state|wifi_load_driver|wifi_change_driver_state|DRIVER_MODULE' | head -20
