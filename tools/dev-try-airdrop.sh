#!/system/bin/sh
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | head -2
sleep 10
echo "=== Awdl/AirDrop logs"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop|WirelessArbiter)' | tail -40
echo
echo "=== NetworkAgent mention"
logcat -d -b all 2>/dev/null | grep -aiE 'NetworkAgent|xos0' | grep -av 'MiShare:Awdl' | tail -15
echo
echo "=== interfaces"
ls /sys/class/net | tr '\n' ' '
