#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== resolver tables count"
dumpsys package $P 2>/dev/null | grep -c 'Activity Resolver Table'
echo
echo "=== all lines mentioning AirDrop or Setting in the whole dump"
dumpsys package $P 2>/dev/null | grep -aE 'MiShareAirDropSetting|AirDropCtaGate|AirDropShare' | head -20
echo
echo "=== packages in the dump"
dumpsys package $P 2>/dev/null | grep -an '^  Package \[' | head
