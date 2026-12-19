#!/system/bin/sh
echo "=== wifi_on setting: $(settings get global wifi_on)"
echo "=== airplane_mode: $(settings get global airplane_mode_on)"
echo
echo "=== WifiController state"
dumpsys wifi 2>/dev/null | grep -iE 'WifiController|WifiStateMachine|ClientModeManager|ActiveModeManager|mWifiEnabled' | head -20
echo
echo "=== current logcat, wifi related, last 200 lines"
logcat -d -t 400 2>/dev/null | grep -aiE 'WifiController|WifiServiceImpl|setWifiEnabled|WifiNative|WifiVendorHal|MiuiWifi|WifiSelfRecovery|wifi.*(fail|error)' | tail -25
