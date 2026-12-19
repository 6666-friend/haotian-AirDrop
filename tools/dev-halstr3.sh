#!/system/bin/sh
L=/vendor/lib64/libwifi-hal-qcom.so
strings -a -t d "$L" | grep -a 'driver state control param'
echo "--- context"
strings -a -t d "$L" | grep -a -B6 -A6 'driver state control param'
