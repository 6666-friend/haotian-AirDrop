#!/system/bin/sh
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
echo "=== Discover result"
logcat -d -b all 2>/dev/null | grep -aE 'Discover OK|Peer discovered|Discover: TCP|Discover failed|/Discover' | tail -6
echo "=== dmesg peer caps / ast"
dmesg | grep -aE 'wt peer caps|Wonder TX via peer' | tail -3
echo "=== XosEngine start"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | grep -aE 'start:|aggregation|rate' | tail -3
