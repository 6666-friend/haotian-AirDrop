#!/system/bin/sh
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | head -1
sleep 5
echo "=== AirDrop receive / engine"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:AirDrop|XosEngine' | tail -12
echo "=== dmesg wonder"
dmesg | grep -aiE 'WonderTap provider initialized|xos|wonder0' | tail -4
