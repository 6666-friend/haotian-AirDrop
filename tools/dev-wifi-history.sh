#!/system/bin/sh
echo "=== setWifiEnabled / controller history"
logcat -d -b all -t 5000 2>/dev/null | grep -aiE 'setWifiEnabled|WifiController|WifiSelfRecovery|wifi_hal_legacy' | tail -40
echo
echo "=== crash buffer"
logcat -d -b crash -t 200 2>/dev/null | grep -aiE 'wifi|hal|supplicant' | head -20
echo
echo "=== wpa_supplicant / hal recent"
logcat -d -b all -t 5000 2>/dev/null | grep -aiE 'wpa_supplicant|hal_legacy' | tail -20
