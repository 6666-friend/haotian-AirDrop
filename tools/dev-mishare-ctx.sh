#!/system/bin/sh
echo "=== mishare process context"
ps -AZ 2>/dev/null | grep -i mishare | head -5
echo
echo "=== mishare uid"
dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -E 'userId|appId' | head -4
echo
echo "=== busybox"
ls -la /data/adb/ksu/bin/busybox 2>/dev/null || echo "no busybox"
echo
echo "=== wonder sysctl now"
cat /proc/sys/net/wonder/wonder_enable 2>/dev/null
