#!/system/bin/sh
echo -1 > /sys/module/wonder/parameters/bw_override
echo "bw_override=$(cat /sys/module/wonder/parameters/bw_override)"
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 8
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | grep -aE 'start:|bring up|could not|wonder0|rate mask|fixed|SET_STATION' | tail -8
