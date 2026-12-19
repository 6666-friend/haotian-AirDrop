#!/system/bin/sh
echo "ra=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_rate_adaptation 2>/dev/null)"
echo "ast=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_ast_override 2>/dev/null)"
echo "pktlog=$(getprop debug.miairdrop.xos_pktlog) log=$(getprop debug.miairdrop.xos_log)"
echo "=== recent AirDropService/Client lines"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:AirDrop(Service|Client|ShareBridge)' | tail -30
echo "=== pkt rx/tx count"
logcat -d -b all 2>/dev/null | grep -ac 'pkt rx'
logcat -d -b all 2>/dev/null | grep -ac 'pkt tx'
echo "=== last pkt lines"
logcat -d -b all 2>/dev/null | grep -aE 'pkt (rx|tx)' | tail -8
