#!/system/bin/sh
M=/data/adb/modules/haotian_peach_fw
echo "=== uptime $(cut -d' ' -f1 /proc/uptime)"
echo "=== module status"
cat "$M/state/status" 2>/dev/null
echo "=== controller.log (head 30)"
head -30 "$M/state/controller.log" 2>/dev/null
echo
echo "=== /dev/wlan"
ls -la /dev/wlan 2>&1
echo
echo "=== wifi"
dumpsys wifi 2>/dev/null | grep -m2 -E 'Wi-Fi is|curState'
ip -o link show wlan0 2>&1 | head -1
echo
echo "=== modules"
lsmod | grep -E '^wonder|^qca_cld3'
echo
echo "=== xos"
/system/bin/service check com.domestic.xoscomm.IDomesticXOsComm/default 2>&1 | head -1
getprop init.svc.haotian_xos
echo
echo "=== HAL errors?"
logcat -d -b all 2>/dev/null | grep -a 'Failed to access driver state control param' | tail -3
logcat -d -b all 2>/dev/null | grep -a 'Wifi HAL started' | tail -3
