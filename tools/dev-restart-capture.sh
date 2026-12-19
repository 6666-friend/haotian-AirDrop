#!/system/bin/sh
kill $(pidof logcat) 2>/dev/null
sleep 1
logcat -c 2>/dev/null
: > /data/local/tmp/airdrop.log
nohup logcat -b all -v time -f /data/local/tmp/airdrop.log >/dev/null 2>&1 &
sleep 1
echo "capture pid: $(pidof logcat)"
ls -la /data/local/tmp/airdrop.log
