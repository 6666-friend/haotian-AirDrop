#!/system/bin/sh
echo "=== state: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "wifi: $(cmd wifi status 2>/dev/null | grep -o 'Wifi is connected to \"[^\"]*\"' | head -1)"
echo "xos: $(/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1)"
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
echo "media id=$ID"
logcat -c
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -2
sleep 16
echo "=== top"
dumpsys activity activities 2>/dev/null | grep -m1 topResumedActivity
echo "=== dmesg PN/raw"
dmesg | grep -aiE 'Wonder raw PN|PN error|set_station_info' | tail -8
echo "=== AirDrop logs"
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine|MiShare:AirDrop(Service|Client)' | tail -20
