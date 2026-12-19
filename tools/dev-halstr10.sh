#!/system/bin/sh
L=/vendor/lib64/libwifi-hal.so
echo "=== /sys/module context"
strings -a -t d "$L" | grep -n '/sys/module' -B4 -A4 | head -20
echo
echo "=== parameters strings"
strings -a "$L" | grep -ai 'parameters' | head -10
echo
echo "=== driver state strings"
strings -a "$L" | grep -ai 'driver state' | head -10
