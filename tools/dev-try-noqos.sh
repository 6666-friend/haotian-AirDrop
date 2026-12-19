#!/system/bin/sh
# experiment: plain (non-QoS) data frames
setprop debug.miairdrop.xos_noqos 1
setprop debug.miairdrop.xos_pktlog 1
setprop debug.miairdrop.xos_log 6
echo "noqos=$(getprop debug.miairdrop.xos_noqos)"
kill $(pidof logcat) 2>/dev/null
sleep 1
logcat -c 2>/dev/null
: > /data/local/tmp/airdrop5.log
nohup logcat -b all -v time -f /data/local/tmp/airdrop5.log >/dev/null 2>&1 &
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
grep -a 'XosEngine.*start:' /data/local/tmp/airdrop5.log | tail -1
echo "=== pkt rx?"
grep -ac 'pkt rx' /data/local/tmp/airdrop5.log
grep -aE 'pkt (tx|rx)|Discover probe failed|Discover probe start' /data/local/tmp/airdrop5.log | tail -12
