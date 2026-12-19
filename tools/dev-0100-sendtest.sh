#!/system/bin/sh
dmesg -c >/dev/null 2>&1
ID=$(content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/')
URI="content://media/external/images/media/$ID"
am force-stop com.miui.mishare.connectivity 2>/dev/null
sleep 1
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "$URI" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -1
sleep 12
echo "=== raw TX hdr dumps"
dmesg | grep -a 'Wonder raw TX hdr' | head -6
echo "=== raw RX hdr dumps"
dmesg | grep -a 'Wonder raw RX hdr' | head -6
echo "=== ADD_STA rsp"
dmesg | grep -a 'ADD_STA_RSP' | head -4
