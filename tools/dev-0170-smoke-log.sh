#!/system/bin/sh
echo "=== MiShare AirDrop lines"
logcat -d -b all 2>/dev/null | grep -aE 'MiShare:(AirDrop|Awdl)' | tail -15
echo "=== XosEngine"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -8
echo "=== status file"
cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null
echo "=== xos service"
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -2
