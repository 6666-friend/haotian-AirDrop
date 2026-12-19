#!/system/bin/sh
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 3
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -20
