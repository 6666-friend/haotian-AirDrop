#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
echo "=== around 'wifi_change_driver_state is on'"
strings -a -t d "$L" | grep -a -B10 -A10 'wifi_change_driver_state is on'
echo
echo "=== DRIVER_MODULE_STORE_PATH context"
strings -a -t d "$L" | grep -a -B6 -A6 'DRIVER_MODULE_STORE_PATH'
