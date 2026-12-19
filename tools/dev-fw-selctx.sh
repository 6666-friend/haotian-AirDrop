#!/system/bin/sh
MOD=/data/adb/modules/haotian_peach_fw
echo "=== selinux label of module firmware dir"
ls -laZ $MOD/firmware 2>/dev/null | head -15
echo
echo "=== label of the dir itself"
ls -laZd $MOD/firmware $MOD 2>/dev/null
echo
echo "=== avc denials (firmware)"
dmesg | grep -a avc | grep -aiE 'firmware|modules' | tail -8
echo
echo "=== module files perms"
ls -la $MOD/firmware | head -8
