#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== all activity class names"
dumpsys package $P 2>/dev/null | grep -oE 'com\.(miui|xiaomi)\.[A-Za-z0-9_.]+' | sort -u | grep -iE 'activity|AirDrop|Receive' | head -40
echo
echo "=== any AirDrop keyword"
dumpsys package $P 2>/dev/null | grep -ai 'airdrop' | head -20
echo
echo "=== compare /product vs /data apks"
ls -la /product/priv-app/MIShare/ 2>/dev/null | head -5
