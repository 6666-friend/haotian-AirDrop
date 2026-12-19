#!/system/bin/sh
M=/data/adb/modules/haotian_peach_fw
echo "=== controller.log"
cat "$M/state/controller.log" 2>/dev/null | head -80
echo
echo "=== status"
cat "$M/state/status" 2>/dev/null
echo
echo "=== wifi services"
getprop init.svc.wpa_supplicant
getprop init.svc.vendor.wifi_hal_legacy
getprop init.svc.haotian_xos
echo
echo "=== wpa_supplicant log (last)"
logcat -d -t 300 2>/dev/null | grep -aiE 'wpa_suppl|wlan0|wifi.*(error|fail)|WifiHAL|wifi_hal' | tail -25
