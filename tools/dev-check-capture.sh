#!/system/bin/sh
date
echo "logcat pid: $(pidof logcat)"
ls -la /data/local/tmp/airdrop.log
tail -3 /data/local/tmp/airdrop.log
