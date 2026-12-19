#!/system/bin/sh
echo "=== off"
cmd wifi set-wifi-enabled disabled 2>&1 | head -2
sleep 3
dumpsys wifi 2>/dev/null | grep -m1 'Wi-Fi is'
echo "=== on"
cmd wifi set-wifi-enabled enabled 2>&1 | head -2
sleep 8
dumpsys wifi 2>/dev/null | grep -m1 'Wi-Fi is'
ip -o link show wlan0 2>&1 | head -1
echo
echo "=== logcat tail"
logcat -d -t 150 2>/dev/null | grep -aiE 'WifiVendorHal|WifiNative|Failed to start Hal|WifiSelfRecovery|STA_START|supplicant' | tail -10
