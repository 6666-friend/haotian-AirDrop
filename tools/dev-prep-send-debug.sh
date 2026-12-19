#!/system/bin/sh
setprop debug.miairdrop.xos_pktlog 1
setprop debug.miairdrop.xos_log 7
kill $(pidof logcat) 2>/dev/null
sleep 1
logcat -c 2>/dev/null
: > /data/local/tmp/send_debug.log
nohup logcat -b all -v time -f /data/local/tmp/send_debug.log >/dev/null 2>&1 &
sleep 1
echo "capture started pid $(pidof logcat), xos_log=$(getprop debug.miairdrop.xos_log)"
