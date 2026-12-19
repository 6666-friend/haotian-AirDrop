#!/system/bin/sh
echo "=== WifiVendorHal / vendor hal messages (full buffer)"
logcat -d -b all 2>/dev/null | grep -aiE 'WifiVendorHal|vendor HAL|wifi_hal_legacy|startHal|HAL died|STA_START_FAILURE|startHal' | tail -40
echo
echo "=== any hal crash"
logcat -d -b crash 2>/dev/null | tail -30
