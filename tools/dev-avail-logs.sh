#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== component enabled/disabled"
dumpsys package $P 2>/dev/null | grep -aE 'disabledComponents|enabledComponents' -A4 | head -20
echo
echo "=== AirDropAvailability logs"
logcat -d -b all 2>/dev/null | grep -aiE 'AirDropAvailability|syncShareEntryEnabled|wonderObserver|isXOSBindable' | tail -20
