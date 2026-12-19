#!/system/bin/sh
echo "=== modules"
lsmod | grep -E '^wonder|^qca_cld3'
echo
echo "=== xos binder"
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1
echo "haotian_xos: $(getprop init.svc.haotian_xos)"
echo
echo "=== HAL failures this boot?"
echo "count Failed to access driver state control: $(logcat -d -b all 2>/dev/null | grep -ac 'Failed to access driver state control param')"
echo "count Wifi HAL started: $(logcat -d -b all 2>/dev/null | grep -ac 'Wifi HAL started')"
logcat -d -b all 2>/dev/null | grep -a 'Wifi HAL started' | tail -2
echo
echo "=== wifi connected?"
dumpsys wifi 2>/dev/null | grep -m1 -E 'Wi-Fi is|mWifiInfo' | head -2
cmd wifi status 2>/dev/null | head -5
echo
echo "=== wonder sysctl"
cat /proc/sys/net/wonder/wonder_enable 2>/dev/null
