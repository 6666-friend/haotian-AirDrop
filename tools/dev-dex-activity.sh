#!/system/bin/sh
for f in /data/app/*/com.miui.mishare.connectivity*/base.apk /product/priv-app/MIShare/MIShare.apk; do
	[ -f "$f" ] || continue
	echo "== $f"
	d=$(unzip -l "$f" 2>/dev/null | awk '{print $4}' | grep -E '\.dex$')
	echo "dex files: $d"
	for x in $d; do
		n=$(unzip -p "$f" "$x" 2>/dev/null | grep -ac 'MiShareAirDropSettingActivity')
		echo "  $x: $n"
	done
done
