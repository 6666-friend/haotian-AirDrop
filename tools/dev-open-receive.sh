#!/system/bin/sh
am start -n com.miui.mishare.connectivity/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | head -2
sleep 2
logcat -d -b all 2>/dev/null | grep -aE 'AirDropService.*(receive|Receiving|receiving started)|acquireReceiveAuthorization' | tail -4
