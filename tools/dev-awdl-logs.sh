#!/system/bin/sh
echo "=== Awdl/AirDrop/Mishare-XOS logs (all)"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop|WirelessArbiter|Xos|XOS)' | tail -80
