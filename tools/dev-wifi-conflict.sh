#!/system/bin/sh
echo "=== wifi status now"
cmd wifi status 2>/dev/null | head -3
echo
echo "=== WifiConflictManager / disconnect logs"
logcat -d -b all 2>/dev/null | grep -aiE 'WifiConflictManager|Post-start|disconnect requested|WiFi recovery' | tail -10
echo
echo "=== mishare send-path logs (AirDropSend / AirDropShare)"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop)' | grep -aiE 'send|share|peer|discover' | tail -20
