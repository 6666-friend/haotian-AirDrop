#!/system/bin/sh
echo "=== before"
dumpsys wifi 2>/dev/null | grep -m2 -E 'Wi-Fi is'
echo "=== enable"
cmd wifi set-wifi-enabled enabled 2>&1 | head -2
sleep 8
echo "=== after"
dumpsys wifi 2>/dev/null | grep -m2 -E 'Wi-Fi is'
ip -o link show wlan0 2>&1 | head -2
getprop init.svc.vendor.wifi_hal_legacy
echo
logcat -d -t 200 2>/dev/null | grep -aiE 'WifiVendorHal|WifiSelfRecovery|Failed to start Hal' | tail -8
