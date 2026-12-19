#!/system/bin/sh
L=/vendor/lib64/libwifi-hal-qcom.so
for s in insmod rmmod modprobe firmware_mode controller qca_cld3 cnss2 wlan_mac /sys/module; do
	printf "%-16s " "$s"
	strings -a "$L" | grep -aic "$s"
done
echo "--- hits"
strings -a "$L" | grep -aiE 'insmod|rmmod|firmware mode|controller|qca_cld3|cnss|/sys/module' | head -20
