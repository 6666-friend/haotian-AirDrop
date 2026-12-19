#!/system/bin/sh
L=/vendor/lib64/libwifi-hal-qcom.so
echo "=== path-like strings"
strings -a "$L" | grep -aE '^/' | sort -u | head -60
