#!/system/bin/sh
logcat -c
am start -a android.intent.action.SEND -t image/jpeg \
  --eu android.intent.extra.STREAM "content://com.miui.gallery.open/raw/%2Fstorage%2Femulated%2F0%2FDCIM%2FCamera%2FIMG_20261218_234301.jpg" \
  -f 0x1 --grant-read-uri-permission 2>&1 | head -2
sleep 3
uiautomator dump /data/local/tmp/ui.xml 2>&1 | head -2
echo "=== nodes with 互传/Apple"
grep -o '<node[^>]*>' /data/local/tmp/ui.xml 2>/dev/null | grep -aiE '互传|Apple|分享' | head -10
