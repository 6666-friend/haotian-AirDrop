#!/system/bin/sh
echo "=== path component contexts/permissions"
for p in /data /data/adb /data/adb/modules /data/adb/modules/haotian_peach_fw /data/adb/modules/haotian_peach_fw/firmware; do
	ls -ldZ "$p" 2>&1
done
echo
echo "=== stock firmware dir for comparison"
ls -ldZ /vendor/firmware_mnt/image /vendor/firmware_mnt/image/peach 2>&1
ls -la /vendor/firmware_mnt/image/peach 2>/dev/null | head -12
echo
echo "=== avc denials mentioning firmware/data (logcat)"
logcat -d -b all 2>/dev/null | grep -i 'avc.*denied' | grep -iE 'firmware|modules|adb' | tail -8
echo
echo "=== dmesg avc"
dmesg | grep -a 'avc:' | tail -8
