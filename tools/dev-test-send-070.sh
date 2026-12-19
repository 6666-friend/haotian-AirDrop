#!/system/bin/sh
echo "=== state: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "wifi: $(cmd wifi status 2>/dev/null | head -1) / $(cmd wifi status 2>/dev/null | grep -o 'Wifi is connected to \"[^\"]*\"' | head -1)"
echo "xos: $(/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1)"
echo "wonder_enable: $(cat /proc/sys/net/wonder/wonder_enable 2>/dev/null)"
echo "NETWORK_FACTORY: $(dumpsys package com.miui.mishare.connectivity 2>/dev/null | grep -m1 'NETWORK_FACTORY: granted')"
echo
logcat -c
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "content://com.miui.gallery.open/raw/%2Fstorage%2Femulated%2F0%2FDCIM%2FCamera%2FIMG_20261218_234301.jpg" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -2
sleep 14
echo "=== top"
dumpsys activity activities 2>/dev/null | grep -m1 topResumedActivity
echo "=== station / discovery"
dmesg | grep -a 'set_station_info' | tail -5
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine|MiShare:AirDrop(Service|Client)|AwdlManager' | tail -25
