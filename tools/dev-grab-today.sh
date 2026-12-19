#!/system/bin/sh
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)"
echo "status: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "wifi: $(cmd wifi status 2>/dev/null | head -1) / $(cmd wifi status 2>/dev/null | grep -o 'Wifi is connected to \"[^\"]*\"' | head -1)"
echo "xos: $(/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1)"
echo "ifaces: $(ls /sys/class/net | tr '\n' ' ')"
echo
echo "=== last MiShare Awdl/AirDrop logs"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(Awdl|AirDrop)|XosEngine' | tail -30
echo
echo "=== dmesg wonder tail"
dmesg | grep -ai 'wonder' | tail -12
