#!/system/bin/sh
echo "=== recent START lines"
logcat -d -b all 2>/dev/null | grep -a 'START u0' | tail -8
echo
echo "=== direct send flow logs"
logcat -d -b all 2>/dev/null | grep -aE 'AirDropShareDialog|Trampoline|AirDropShare' | tail -10
