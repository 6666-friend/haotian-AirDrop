#!/system/bin/sh
setprop debug.miairdrop.xos_noqos 0
p=$(pidof logcat)
[ -n "$p" ] && kill $p
rm -f /data/local/tmp/airdrop.log /data/local/tmp/airdrop2.log /data/local/tmp/airdrop3.log /data/local/tmp/airdrop5.log
ls -la /data/local/tmp/airdrop*.log 2>/dev/null
echo "pktlog=$(getprop debug.miairdrop.xos_pktlog) log=$(getprop debug.miairdrop.xos_log) noqos=$(getprop debug.miairdrop.xos_noqos)"
df -h /data/local/tmp | tail -1
