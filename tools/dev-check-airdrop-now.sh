#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop)|XosEngine|AwdlServiceClient|NetworkAgent' | tail -30
echo
echo "=== wake state"
dumpsys activity activities 2>/dev/null | grep -m3 -E 'mResumedActivity|topResumedActivity'
echo
ls /sys/class/net | tr '\n' ' '
