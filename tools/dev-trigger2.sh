#!/system/bin/sh
echo "=== screen state: $(dumpsys power 2>/dev/null | grep -m1 'mWakefulness=')"
am start -n com.miui.mishare.connectivity/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | head -2
sleep 12
echo "=== misc mishare lines"
logcat -d -b all 2>/dev/null | grep -aiE 'mishare' | tail -20
echo "=== top activity"
dumpsys activity activities 2>/dev/null | grep -m2 -E 'ResumedActivity|mFocusedApp|topResumedActivity'
echo "=== ifaces"
ls /sys/class/net | tr '\n' ' '
