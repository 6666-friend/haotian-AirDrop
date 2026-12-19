#!/system/bin/sh
echo "=== tags with wifi/hal errors"
logcat -d -b all 2>/dev/null | grep -aiE 'WifiHAL|wifi_hal|WifiHal|wifi_hal_legacy|hal_start|vendor.qti.hardware.wifi|android.hardware.wifi' | tail -30
echo
echo "=== around the last failure (23:43:24-27)"
logcat -d -b all 2>/dev/null | grep -a '23:43:2[4-7]' | grep -aiE 'wifi|hal|supplicant' | head -40
