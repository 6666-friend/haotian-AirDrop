#!/system/bin/sh
echo Y > /sys/module/qca_cld3_peach_v2/parameters/wonder_rate_adaptation
echo "rate_adaptation=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_rate_adaptation)"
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
sleep 14
echo "=== TX comp 122"
dmesg | grep -aE 'Wonder TX comp len 122 ' | head -4
echo "=== pkt rx count: $(logcat -d -b all 2>/dev/null | grep -ac 'pkt rx')"
echo "=== rate adaptation log"
dmesg | grep -a 'rate adaptation' | head -3
echo "=== ast via peer"
dmesg | grep -a 'Wonder TX via peer' | head -2
