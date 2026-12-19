#!/system/bin/sh
echo "=== last controller records"
dumpsys wifi 2>/dev/null | grep -a 'rec\[' | tail -8
echo
echo "=== wifi state line"
dumpsys wifi 2>/dev/null | grep -m1 'Wi-Fi is'
echo
echo "=== recent errors"
logcat -d -t 300 2>/dev/null | grep -aiE 'WifiServiceImpl|WifiController|WifiVendorHal|WifiNative|WifiClientMode|WifiSelfRecovery' | tail -20
