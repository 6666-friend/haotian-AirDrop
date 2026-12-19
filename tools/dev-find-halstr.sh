#!/system/bin/sh
for d in /vendor/lib64 /vendor/bin /vendor/lib64/hw /apex/com.android.wifi/lib64; do
	[ -d "$d" ] || continue
	find "$d" -maxdepth 2 -type f 2>/dev/null | while read f; do
		if strings -a "$f" 2>/dev/null | grep -q 'driver state control param'; then
			echo "FOUND: $f"
		fi
	done
done
echo "--- done"
