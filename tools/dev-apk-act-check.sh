#!/system/bin/sh
APK=$(pm path com.miui.mishare.connectivity | head -1 | sed 's/package://')
echo "active apk: $APK"
echo "data apk:"
ls -la /data/app/*/com.miui.mishare.connectivity*/base.apk 2>/dev/null
echo
for f in "$APK" /product/priv-app/MIShare/MIShare.apk; do
	echo "== $f"
	if [ -f "$f" ]; then
		unzip -l "$f" 2>/dev/null | grep -c '\.dex'
		for d in $(unzip -Z1 "$f" 2>/dev/null | grep '\.dex$' | head -5); do
			n=$(unzip -p "$f" "$d" 2>/dev/null | strings | grep -c 'MiShareAirDropSettingActivity')
			echo "  $d: $n"
		done
	fi
done
