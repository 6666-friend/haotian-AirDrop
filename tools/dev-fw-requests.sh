#!/system/bin/sh
echo "=== every request for peach/… in dmesg (with result)"
dmesg | grep -a 'peach/' | tail -20
echo
echo "=== all 'loading … failed' under our dir (last 15)"
dmesg | grep -a 'haotian_peach_fw/firmware' | tail -15
echo
echo "=== did the loader then succeed from the stock path? (modem/ois lines)"
dmesg | grep -aiE 'loaded|firmware.*(success|ok)' | head -8
echo
echo "=== our firmware dir tree"
ls -la /data/adb/modules/haotian_peach_fw/firmware/
ls -la /data/adb/modules/haotian_peach_fw/firmware/wlan/qca_cld/peach_v2/ 2>/dev/null
