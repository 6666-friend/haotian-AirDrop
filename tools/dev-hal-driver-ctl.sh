#!/system/bin/sh
P=$(pidof android.hardware.wifi-service 2>/dev/null | awk '{print $1}')
echo "hal pid=$P"
ls -l /proc/$P/exe 2>/dev/null
echo
echo "=== strings: driver state control"
BIN=$(readlink /proc/$P/exe)
echo "bin=$BIN"
strings -a "$BIN" 2>/dev/null | grep -iE 'driver state|state control|qca_cld|load.*driver|/sys/' | head -20
echo
echo "=== find any lib with that string"
for f in /vendor/lib64/*.so /vendor/bin/hw/*; do :; done
echo
echo "=== relevant /sys module params"
ls /sys/module/qca_cld3_peach_v2/parameters/ 2>/dev/null | head -20
ls /sys/class/wifi* 2>/dev/null | head
