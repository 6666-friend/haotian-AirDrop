#!/system/bin/sh
L=/vendor/lib64/libwifi-hal-qcom.so
echo "=== strings of interest"
strings -a "$L" | grep -aiE 'driver state|state control|/sys/|qca_cld|wlan|unload|load.*driver' | head -40
