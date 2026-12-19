#!/system/bin/sh
echo "=== send attempts (Ask/Discover)"
logcat -d -b all 2>/dev/null | grep -aE 'sendToDevice|/Ask|Discover OK|Peer discovered|Ask timed' | tail -25
echo "=== all AirDropClient"
logcat -d -b all 2>/dev/null | grep -a 'AirDropClient' | tail -12
