#!/system/bin/sh
echo "=== wifi-service messages 23:40:05-08"
logcat -d -b all 2>/dev/null | grep -a '23:40:0[5-8]' | grep -aiE 'wifi-service|wifi_hal|WifiHal|WifiNative|WifiVendorHal|insmod|driver' | head -40
