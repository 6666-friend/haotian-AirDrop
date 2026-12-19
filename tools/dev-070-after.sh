#!/system/bin/sh
echo "=== trampoline component state"
dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -a -A3 'enabledComponents'
echo
echo "=== recent AirDrop/mishare logs"
logcat -d -b all 2>/dev/null | grep -aiE 'AirDrop|sharop|mishare' | grep -aiE 'Awdl|AirDrop|trampoline|Dialog|error|finish' | tail -20
echo
echo "=== any crash"
logcat -d -b crash 2>/dev/null | tail -10
echo
echo "=== State of wonder"
cat /proc/sys/net/wonder/wonder_enable
lsmod | grep -E 'wonder|qca_cld3'
