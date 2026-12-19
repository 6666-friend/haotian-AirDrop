#!/system/bin/sh
echo "version: $(grep '^version=' /data/adb/modules/haotian_peach_fw/module.prop)"
echo "status: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "ast_override=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_ast_override 2>/dev/null)"
echo "ast_overrides=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_ast_overrides 2>/dev/null)"
echo "rate_adaptation=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_rate_adaptation 2>/dev/null)"
echo "bw_override=$(cat /sys/module/wonder/parameters/bw_override 2>/dev/null)"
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
sleep 16
echo "=== ast override lines"
dmesg | grep -a 'Wonder TX via peer' | head -5
echo "=== ast_overrides count: $(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_ast_overrides 2>/dev/null)"
echo "=== TX comp 122"
dmesg | grep -aE 'Wonder TX comp len (98|118|122) ' | head -8
echo "=== pkt rx count: $(logcat -d -b all 2>/dev/null | grep -ac 'pkt rx')"
logcat -d -b all 2>/dev/null | grep -aE 'pkt (tx|rx)|Discover probe failed|Discover probe start' | tail -8
echo "=== engine aggregation"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | grep -a 'aggregation' | tail -1
