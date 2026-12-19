#!/system/bin/sh
echo "=== compare module parameters: stock vs ours"
echo "--- ours (current)"
ls /sys/module/qca_cld3_peach_v2/parameters/ 2>/dev/null | sort

echo
echo "--- swap to stock"
stop haotian_xos 2>/dev/null
rmmod wonder 2>&1
rmmod qca_cld3_peach_v2 2>&1
sleep 1
insmod /vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko 2>&1
echo "rc=$?"
sleep 3
ls /sys/module/qca_cld3_peach_v2/parameters/ 2>/dev/null | sort
echo "initstate: $(cat /sys/module/qca_cld3_peach_v2/initstate 2>/dev/null)"

echo
echo "--- does the HAL work now with stock driver?"
cmd wifi set-wifi-enabled enabled 2>&1 | head -2
sleep 6
dumpsys wifi 2>/dev/null | grep -m1 'Wi-Fi is'
ip -o link show wlan0 2>&1 | head -1
