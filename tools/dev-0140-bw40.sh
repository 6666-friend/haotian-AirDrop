#!/system/bin/sh
echo 1 > /sys/module/wonder/parameters/bw_override
echo "bw_override=$(cat /sys/module/wonder/parameters/bw_override)"
setprop debug.miairdrop.xos_pktlog 1
setprop debug.miairdrop.xos_log 6
dmesg -c >/dev/null 2>&1
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
logcat -c 2>/dev/null
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 14
echo "=== engine start / up"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | grep -aE 'start:|WLAN wonder0|bring up|could not|fixed|rate mask' | tail -6
echo "=== TX comp 122"
dmesg | grep -aE 'Wonder TX comp len (98|118|122) ' | head -6
echo "=== pkt rx count: $(logcat -d -b all 2>/dev/null | grep -ac 'pkt rx')"
logcat -d -b all 2>/dev/null | grep -aE 'AirDropClient|pkt (tx|rx)' | tail -5
