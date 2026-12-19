#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -aE 'AirDropBleAdvertiser|AdvertisingSet' | tail -20
echo
echo "=== all Advertisement keywords in mishare (last)"
logcat -d -b all 2>/dev/null | grep -ai 'mishare' | grep -aiE 'advertis' | tail -10
