#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop|WifiConflict)|XosEngine' | tail -25
echo
echo "=== ifaces"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== wifi"
cmd wifi status 2>/dev/null | head -2
