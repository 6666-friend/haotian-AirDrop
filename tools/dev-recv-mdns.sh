#!/system/bin/sh
echo "=== mdns/XOS/ble-advertise after receive start"
logcat -d -b all 2>/dev/null | grep -aE '12-19 00:(19:[3-5][0-9]|2[0-9]:[0-5][0-9])' | grep -aiE 'mdns|AirDropBleAdvert|XosEngine|AirDropService' | head -40
