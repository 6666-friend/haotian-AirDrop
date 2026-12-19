#!/system/bin/sh
echo "=== wonder sysctl"
ls -la /proc/sys/net/wonder/ 2>&1
cat /proc/sys/net/wonder/wonder_enable 2>&1
echo "(end)"
echo
echo "=== wonder dmesg"
dmesg | grep -aE 'wonder|bond' | tail -8
echo
echo "=== xos_bridge process"
ps -A 2>/dev/null | grep -iE 'xos_bridge|haotian_xos' | head -5
echo
echo "=== binder list check"
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -2
