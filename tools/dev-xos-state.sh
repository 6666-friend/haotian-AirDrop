#!/system/bin/sh
M=/data/adb/modules/haotian_peach_fw
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)"
echo
echo "=== module state"
ls "$M/state" 2>/dev/null
echo "--- status:"
cat "$M/state/status" 2>/dev/null
echo "--- controller.log (tail):"
tail -20 "$M/state/controller.log" 2>/dev/null
echo "--- launcher.log (tail):"
tail -5 "$M/state/launcher.log" 2>/dev/null
echo
echo "=== modules"
lsmod | grep -E '^wonder|^qca_cld3'
echo
echo "=== net"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== binder"
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -2
echo
echo "=== init svc"
getprop init.svc.haotian_xos
getprop init.svc.miairdrop_xos
echo
echo "=== sysctl"
cat /proc/sys/net/wonder/wonder_enable 2>/dev/null
echo
echo "=== disabled?"
ls "$M/disable" 2>/dev/null || echo "(enabled)"
