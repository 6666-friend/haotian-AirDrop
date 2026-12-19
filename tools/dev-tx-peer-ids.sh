#!/system/bin/sh
# fresh send session, then read TX trace peer ids for small (unicast SYN) frames
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 8
echo "=== TX trace small frames"
dmesg | grep -a 'Wonder TX trace' | awk '{len=$NF; for(i=1;i<=NF;i++) if($i=="len") len=$(i+1); if(len+0<200) print}' | tail -20
echo "=== TX trace all lens/peer summary"
dmesg | grep -a 'Wonder TX trace' | awk '{for(i=1;i<=NF;i++){if($i=="peer")p=$(i+1); if($i=="len")l=$(i+1)}; print l, p}' | sort | uniq -c | head
