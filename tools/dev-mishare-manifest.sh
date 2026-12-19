#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== versions / user state"
dumpsys package $P 2>/dev/null | grep -aE 'versionName=|versionCode=|User 0:|installed=|hidden=' | head -20
echo
for f in /data/app/*/com.miui.mishare.connectivity*/base.apk /product/priv-app/MIShare/MIShare.apk; do
	[ -f "$f" ] || continue
	n=$(unzip -p "$f" AndroidManifest.xml 2>/dev/null | strings | grep -c 'MiShareAirDropSetting')
	echo "$f -> manifest hit: $n"
done
