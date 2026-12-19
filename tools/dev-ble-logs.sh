#!/system/bin/sh
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(AirDropBle|AirDropService|Awdl)' | grep -aiE 'advertis|BLE|scann' | tail -30
