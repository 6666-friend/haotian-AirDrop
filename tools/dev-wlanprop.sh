#!/system/bin/sh
echo "=== wlan.driver.status: [$(getprop wlan.driver.status)]"
getprop | grep -i 'wlan.driver\|wifi.*driver' | head -10
echo
echo "=== /proc/modules qca line"
grep -a qca_cld3 /proc/modules | head -3
echo
echo "=== /proc/modules wlan?"
grep -a '^wlan ' /proc/modules | head -3
echo
echo "=== /sys/module/wlan exists?"
ls -d /sys/module/wlan 2>&1
echo
echo "=== boot_wlan string in HAL libs?"
for f in /vendor/lib64/libwifi-hal.so /vendor/lib64/libwifi-hal-qcom.so /vendor/lib64/libcne.so; do
	printf "%s: " "$(basename $f)"; strings -a "$f" | grep -ac boot_wlan
done
