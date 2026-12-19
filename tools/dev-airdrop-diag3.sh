#!/system/bin/sh
echo "=== mishare errors/exceptions 23:55-23:59"
logcat -d -b all 2>/dev/null | grep -aE '12-18 23:5[5-9]' | grep -aE ' (E|W|F) ' | grep -aiE 'mishare|xos|airdrop|awdl|wonder' | head -40
echo
echo "=== any xos/awdl tag at all"
logcat -d -b all 2>/dev/null | grep -aiE 'xos_bridge|XOS|AirDrop|AWDL' | grep -av 'QuickScannerController\|MiShareAirDropSettingActivity\|MIUIInput\|VRI\[' | tail -40
echo
echo "=== mishare crashes"
logcat -d -b crash 2>/dev/null | grep -aiE 'mishare|xos' | head -10
