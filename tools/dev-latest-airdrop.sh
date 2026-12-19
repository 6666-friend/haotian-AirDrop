#!/system/bin/sh
echo "ra=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_rate_adaptation 2>/dev/null)"
echo "=== recent AirDrop log (last 25)"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:AirDrop(Service|Client|ShareBridge)' | tail -25
echo "=== pkt rx count: $(logcat -d -b all 2>/dev/null | grep -ac 'pkt rx')"
echo "=== last 12 pkt"
logcat -d -b all 2>/dev/null | grep -aE 'pkt (rx|tx)' | tail -12
