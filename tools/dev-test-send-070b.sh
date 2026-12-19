#!/system/bin/sh
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
echo "media id=$ID"
if [ -z "$ID" ]; then
  echo "=== content query raw"
  content query --uri content://media/external/images/media --projection _id 2>&1 | head -3
  exit 0
fi
URI="content://media/external/images/media/$ID"
logcat -c
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -2
sleep 14
echo "=== top"
dumpsys activity activities 2>/dev/null | grep -m1 topResumedActivity
echo "=== station add / discovery"
dmesg | grep -a 'set_station_info' | tail -3
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine|MiShare:AirDrop(Service|Client)|AwdlManager' | tail -20
