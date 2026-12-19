#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== version"
dumpsys package $P 2>/dev/null | grep -aE 'versionName|versionCode|codePath|resourcePath' | head -6
echo
echo "=== activities with airDrop"
dumpsys package $P 2>/dev/null | grep -aiE 'Activity.*AirDrop|AirDrop.*Activity|activity ' | head -30
echo
echo "=== package path / updated system app?"
pm path $P 2>/dev/null
ls -la /system_ext/app/*/ 2>/dev/null | grep -i mishare | head
ls -la /data/app/*/com.miui.mishare.connectivity* 2>/dev/null | head -5
