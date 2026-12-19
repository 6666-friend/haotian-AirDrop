#!/system/bin/sh
L=/vendor/lib64/libwifi-hal-qcom.so
echo "=== strings with state/param"
strings -a "$L" | grep -aiE 'state|param|con_mode|fwpath|driver' | head -40
