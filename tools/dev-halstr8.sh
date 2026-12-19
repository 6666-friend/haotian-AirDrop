#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
echo "=== qca_cld3 related strings"
strings -a "$L" | grep -ai -B3 -A3 'qca_cld3' | head -40
echo
echo "=== /sys/module context"
strings -a "$L" | grep -ai -B4 -A4 '/sys/module' | head -20
