#!/system/bin/sh
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)"
echo "=== state"
ls /sys/class/net | tr '\n' ' '
echo
lsmod | grep -E '^wonder|^qca_cld3'
cat /proc/sys/net/wonder/wonder_enable 2>/dev/null
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1
echo
echo "=== xos_bridge process"
ps -A 2>/dev/null | grep -iE 'xos_bridge' | head -3
echo
echo "=== wonder dmesg"
dmesg | grep -aiE 'wonder|wondertap' | tail -15
echo
echo "=== mishare/xos logcat (last 6000 lines, filtered)"
logcat -d -b all -t 6000 2>/dev/null | grep -aiE 'mishare|xoscomm|xos_bridge|xos/' | tail -40
