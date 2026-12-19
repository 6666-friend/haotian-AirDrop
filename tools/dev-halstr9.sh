#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
echo "=== strings mentioning param / parameters / con_mode / state"
strings -a "$L" | grep -aiE 'param|con_mode|driver_state|wifi_state|/sys' | head -40
