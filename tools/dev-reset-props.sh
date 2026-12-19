#!/system/bin/sh
setprop debug.miairdrop.xos_mcs ""
p=$(pidof logcat)
[ -n "$p" ] && kill $p
rm -f /data/local/tmp/exp1.log
echo "mcs=[$(getprop debug.miairdrop.xos_mcs)] log=$(getprop debug.miairdrop.xos_log) pktlog=$(getprop debug.miairdrop.xos_pktlog)"
