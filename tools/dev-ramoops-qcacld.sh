#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
echo "=== qcacld / peach_v2 lines in the 1240..1253 s window"
awk '/^\[ *12(4[0-9]|5[0-3])\./ && /peach_v2/' "$L" | tail -40
echo
echo "=== any WMI / FW / vdev / passthrough lines in that window"
awk '/^\[ *12(4[0-9]|5[0-3])\./' "$L" | grep -iE 'wmi|fw |vdev|passthru|passthrough|assert|target|cnss' | tail -25
