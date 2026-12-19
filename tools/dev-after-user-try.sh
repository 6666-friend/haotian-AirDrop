#!/system/bin/sh
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)"
echo "=== recent MiShare AWDL/AirDrop logs"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop|WirelessArbiter|WifiConflict)|XosEngine' | tail -60
echo
echo "=== AirDropShareTrampoline / share intents"
logcat -d -b all 2>/dev/null | grep -aiE 'AirDropShareTrampoline|ACTION_SEND|chooser' | tail -15
echo
echo "=== interfaces"
ls /sys/class/net | tr '\n' ' '
