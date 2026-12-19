#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -a 'MiShare:AirDrop' | tail -40
