#!/system/bin/sh
echo "=== recent AirDrop send-side logs"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(AirDrop|Awdl)|XosEngine' | tail -40
echo
echo "=== top activity / ifaces"
dumpsys activity activities 2>/dev/null | grep -m1 topResumedActivity
ls /sys/class/net | tr '\n' ' '
