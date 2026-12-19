#!/system/bin/sh
echo "=== current state"
uptime 2>/dev/null | head -1
lsmod | grep -E '^wonder|^qca_cld3'
ls /sys/class/net | tr '\n' ' '
echo
echo "=== wifi service props"
getprop | grep -E 'init\.svc\.(wpa_supplicant|vendor\.wifi|.*wifi.*)' | head -10
echo
echo "=== mishare version"
dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -E 'versionName|versionCode' | head -3
echo
echo "=== xos binder?"
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -2
echo
echo "=== wonder sysctl"
cat /proc/sys/net/wonder/wonder_enable 2>/dev/null
