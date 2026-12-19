#!/system/bin/sh
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 2
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
logcat -c
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -2
sleep 20
echo "=== logs"
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine|MiShare:AirDrop(Service|Client)' | tail -30
echo "=== dmesg"
dmesg | grep -aiE 'set_station_info|PN error|raw PN|invalid-peer' | tail -5
