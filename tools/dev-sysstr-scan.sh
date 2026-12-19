#!/system/bin/sh
for f in /vendor/bin/hw/android.hardware.wifi-service /vendor/lib64/libwifi-hal.so /vendor/lib64/libwifi-hal-qcom.so /vendor/lib64/libcne.so /vendor/lib64/libwifi-service.so; do
	[ -f "$f" ] || continue
	echo "## $f"
	strings -a "$f" | grep -aE '^/sys|boot_wlan|/proc/' | sort -u | head -20
done
