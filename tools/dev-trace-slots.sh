#!/system/bin/sh
setprop debug.miairdrop.xos_log 7
setprop debug.miairdrop.xos_tlvdump 1
kill $(pidof logcat) 2>/dev/null
sleep 1
logcat -c 2>/dev/null
: > /data/local/tmp/exp_trace.log
nohup logcat -b all -v time -f /data/local/tmp/exp_trace.log >/dev/null 2>&1 &
sleep 1
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 12
echo "=== Send data lines"
grep -a 'Send data' /data/local/tmp/exp_trace.log | head -8
echo "=== tlv lines sample"
grep -a 'tlv ' /data/local/tmp/exp_trace.log | head -12
