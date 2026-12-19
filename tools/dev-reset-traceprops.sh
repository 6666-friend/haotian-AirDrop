#!/system/bin/sh
setprop debug.miairdrop.xos_log ""
setprop debug.miairdrop.xos_tlvdump 0
p=$(pidof logcat)
[ -n "$p" ] && kill $p
echo "log=[$(getprop debug.miairdrop.xos_log)] tlvdump=$(getprop debug.miairdrop.xos_tlvdump)"
