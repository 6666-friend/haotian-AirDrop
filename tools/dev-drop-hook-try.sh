#!/system/bin/sh
echo "=== remove the bring-up LSPosed hook so MiShare's own registration runs"
pm uninstall airdrop.haotian.wonderstub 2>&1 | head -2
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | head -1
sleep 10
echo
echo "=== Awdl/AirDrop/NetworkAgent logs"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop)|NetworkAgent|XosEngine' | tail -40
