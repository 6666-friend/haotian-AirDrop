#!/system/bin/sh
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 15
echo "=== dmesg: ADD_STA_RSP"
dmesg | grep -a 'ADD_STA_RSP' | tail -10
echo "=== dmesg: small TX frames (len<160)"
dmesg | grep -a 'Wonder TX trace' | awk '{for(i=1;i<=NF;i++){if($i=="stage")s=$(i+1); if($i=="len")l=$(i+1); if($i=="result")r=$(i+1); if($i=="count")c=$(i+1)}; if(l+0<160) print "stage="s" len="l" result="r" count="c}' | tail -30
echo "=== XosEngine add peer / station"
logcat -d -b all 2>/dev/null | grep -aE 'XosEngine' | tail -12
