#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
echo "=== around 'Failed to load WiFi driver'"
strings -a -t d "$L" | grep -a 'Failed to load WiFi driver' -B8 -A8
echo
echo "=== /vendor/lib/modules"
ls -la /vendor/lib/modules 2>/dev/null | head
echo
echo "=== /vendor_dlkm/lib/modules qca"
ls -la /vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko 2>/dev/null
echo
echo "=== /vendor/etc/init/init.vendor.wlan.rc"
cat /vendor/etc/init/init.vendor.wlan.rc 2>/dev/null | head -40
