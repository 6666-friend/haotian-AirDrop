#!/system/bin/sh
echo "=== seapp contexts for platform apps"
grep -n 'platform_app' /system/etc/selinux/plat_seapp_contexts 2>/dev/null | head -5
ls /vendor/etc/selinux/ 2>/dev/null | head -10
grep -rn 'platform_app' /vendor/etc/selinux/*seapp* 2>/dev/null | head -5
echo
echo "=== Mishare seinfo"
dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -iE 'seinfo|sharedUser|uid' | head -6
echo
echo "=== does the numeric suffix come from somewhere? (grep _36)"
grep -n 'platform_app_36' /system/etc/selinux/*seapp* /vendor/etc/selinux/*seapp* 2>/dev/null | head -3
echo
echo "=== enforce?"
getenforce
