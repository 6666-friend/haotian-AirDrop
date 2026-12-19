#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== update/install flags"
dumpsys package $P 2>/dev/null | grep -aiE 'lastUpdateTime|firstInstallTime|updatedSystemApp|rollback|staged|hidden=' | head -20
echo
echo "=== any rollback/downgrade in logcat"
logcat -d -b all 2>/dev/null | grep -aiE 'rollback|downgrade|revert.*mishare|mishare.*revert' | tail -10
echo
echo "=== pm path / commandline"
pm path $P 2>/dev/null
cmd package resolve-activity --brief -n $P/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | tail -2
cmd package resolve-activity --brief -n $P/com.xiaomi.sharop.AirDropShareTrampolineActivity 2>&1 | tail -1
