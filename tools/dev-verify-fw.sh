#!/system/bin/sh
echo "=== uptime"
cat /proc/uptime
echo
echo "=== firmware_class.path"
cat /sys/module/firmware_class/parameters/path 2>/dev/null
echo
echo "=== amss20 load lines"
dmesg | grep -a 'amss20' | tail -10
echo
echo "=== any -13 from our dir?"
dmesg | grep -a 'haotian_peach_fw/firmware' | grep -a 'failed' | tail -5
echo
echo "=== avc denied kernel->adb"
logcat -d -b all 2>/dev/null | grep -a 'avc.*denied' | grep -aiE 'adb_data_file|firmware_file' | tail -5
echo
echo "=== module installed?"
ls /data/adb/modules/haotian_peach_fw 2>/dev/null
echo "--- sepolicy.rule:"
cat /data/adb/modules/haotian_peach_fw/sepolicy.rule 2>/dev/null
echo
echo "=== wifi"
ip -o link show wlan0 2>/dev/null | head -2
iw dev wlan0 scan 2>&1 | head -3
