#!/system/bin/sh
echo "=== dumpsys wifi (state lines)"
dumpsys wifi 2>/dev/null | grep -iE 'Wi-Fi is|mWifiState|curState|ClientModeImpl.*state|supplicant|Supplicant' | head -15
echo
echo "=== logcat wifi errors (boot window)"
logcat -d -b all 2>/dev/null | grep -aiE 'WifiService|WifiVendorHal|SupplicantStaIfaceHal|wpa_supplicant|WifiNative|WifiClientMode' | grep -aiE 'error|fail|fail|disable|enable|state' | tail -25
echo
echo "=== wpa_supplicant dmesg"
dmesg | grep -aiE 'wpa|wlan0.*(up|down)|hdd_open|hdd_start' | tail -10
