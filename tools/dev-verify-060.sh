#!/system/bin/sh
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)  status: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "wifi: $(cmd wifi status 2>/dev/null | head -1)"
echo "wifi connected: $(cmd wifi status 2>/dev/null | grep -o 'Wifi is connected to \"[^\"]*\"' | head -1)"
echo "xos: $(/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1)"
echo "wonder_enable: $(cat /proc/sys/net/wonder/wonder_enable 2>/dev/null)"
echo "NETWORK_FACTORY: $(dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -m1 'NETWORK_FACTORY: granted')"
echo
echo "=== trigger AirDrop page"
am force-stop com.miui.mishare.connectivity 2>/dev/null
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.miui.mishare.activity.MiShareAirDropSettingActivity 2>&1 | head -1
sleep 8
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop)|XosEngine.*mdns' | tail -25
