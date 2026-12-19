#!/system/bin/sh
echo "=== MiShare AirDrop around 16:07-16:09"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(AirDrop|Awdl|OneHop|MiShareService)' | tail -25
echo "=== errors from mishare"
logcat -d -b all 2>/dev/null | grep -a 'mishare' | grep -aiE 'error|exception|fail' | tail -8
