#!/system/bin/sh
echo "version: $(grep '^version=' /data/adb/modules/haotian_peach_fw/module.prop)"
echo "status: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
dmesg -c >/dev/null 2>&1
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 14
echo "=== TX comp (small frames)"
dmesg | grep -a 'Wonder TX comp' | head -12
echo "=== TX hdr small"
dmesg | grep -a 'Wonder raw TX hdr' | head -6
