#!/system/bin/sh
echo "=== MiShare logs 00:06:37-38"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:06:3[7-9]' | grep -aE '25205|MiShare|TransActivity|AirDropShareBridge|AirDrop' | head -50
