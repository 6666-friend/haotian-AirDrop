#!/system/bin/sh
echo "=== wifi-service messages at boot (23:39:30-23:40:05)"
logcat -d -b all 2>/dev/null | grep -a 'android.hardware.wifi-service' | grep -aE '12-18 23:39|12-18 23:40:0[0-5]' | head -40
echo
echo "=== WifiVendorHal / WifiHal / WifiNative at boot"
logcat -d -b all 2>/dev/null | grep -aE '12-18 23:39' | grep -aiE 'WifiVendorHal|WifiHalAidl|startHal|isStarted|WifiNative|HAL start' | head -30
