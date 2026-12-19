#!/system/bin/sh
echo "=== all lines from miShare pid around 00:00:07.2-7.4"
logcat -d -b all 2>/dev/null | grep -aE '00:00:07\.[2-4]' | grep -aE '32503|MiShare|NetworkAgent|awdl' | head -40
echo
echo "=== any SecurityException"
logcat -d -b all 2>/dev/null | grep -aiE 'SecurityException' | tail -10
echo
echo "=== NETWORK_FACTORY current"
dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -a 'NETWORK_FACTORY' | head -4
