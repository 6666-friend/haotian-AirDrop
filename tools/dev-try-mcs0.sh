#!/system/bin/sh
# experiment: force the engine's fixed TX rate to MCS 0
setprop debug.miairdrop.xos_mcs 0
setprop debug.miairdrop.xos_pktlog 1
setprop debug.miairdrop.xos_log 6
echo "mcs=$(getprop debug.miairdrop.xos_mcs)"
kill $(pidof logcat) 2>/dev/null
sleep 1
logcat -c 2>/dev/null
: > /data/local/tmp/exp1.log
nohup logcat -b all -v time -f /data/local/tmp/exp1.log >/dev/null 2>&1 &
sleep 1
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 14
echo "=== start line"
grep -a 'XosEngine.*start:' /data/local/tmp/exp1.log | tail -1
echo "=== pkt rx count: $(grep -ac 'pkt rx' /data/local/tmp/exp1.log)"
grep -aE 'pkt (tx|rx)|Discover probe failed' /data/local/tmp/exp1.log | tail -8
