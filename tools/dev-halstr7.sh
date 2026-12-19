#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
for s in insmod rmmod modprobe firmware_mode controller qca_cld3 cnss2 /sys/module; do
	printf "%-16s " "$s"
	strings -a "$L" | grep -aic "$s"
done
echo "--- state/param hits"
strings -a "$L" | grep -aiE 'state|/sys|/proc|module|driver' | head -30
