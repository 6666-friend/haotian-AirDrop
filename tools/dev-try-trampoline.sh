#!/system/bin/sh
logcat -c
am start -n com.miui.mishare.connectivity/com.xiaomi.sharop.AirDropShareTrampolineActivity \
  -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "content://com.miui.gallery.open/raw/%2Fstorage%2Femulated%2F0%2FDCIM%2FCamera%2FIMG_20261218_234301.jpg" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -3
sleep 8
echo "=== logs"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop)|AirDropShareTrampoline|AirDropShareDialog|XosEngine' | tail -25
echo "=== top activity"
dumpsys activity activities 2>/dev/null | grep -m2 -E 'ResumedActivity|topResumedActivity'
