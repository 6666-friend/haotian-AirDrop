#!/system/bin/sh
setprop debug.miairdrop.xos_pktlog 1
setprop debug.miairdrop.xos_log 6
echo "pktlog=$(getprop debug.miairdrop.xos_pktlog) log=[$(getprop debug.miairdrop.xos_log)]"
kill $(pidof logcat) 2>/dev/null
sleep 1
logcat -c 2>/dev/null
: > /data/local/tmp/airdrop4.log
nohup logcat -b all -v time -f /data/local/tmp/airdrop4.log >/dev/null 2>&1 &
sleep 1
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -2
sleep 20
echo "=== engine lines (head 30)"
grep -a 'XosEngine' /data/local/tmp/airdrop4.log | head -30
echo "=== pkt lines"
grep -a 'XosEngine.*pkt ' /data/local/tmp/airdrop4.log | head -30
