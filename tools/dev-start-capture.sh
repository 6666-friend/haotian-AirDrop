#!/system/bin/sh
# Start a background logcat capture to /data/local/tmp/airdrop.log
logcat -c 2>/dev/null
kill $(pidof logcat) 2>/dev/null
nohup logcat -b all -v time -f /data/local/tmp/airdrop.log >/dev/null 2>&1 &
sleep 1
echo "capture pid: $(pidof logcat)"
ls -la /data/local/tmp/airdrop.log
