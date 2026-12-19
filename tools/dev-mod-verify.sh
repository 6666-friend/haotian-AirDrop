#!/system/bin/sh
echo "=== module dirs"
ls -la /data/adb/modules_update/haotian_peach_fw 2>/dev/null | head -12
ls -la /data/adb/modules/haotian_peach_fw 2>/dev/null | head -12
echo
echo "=== preinit files"
ls -la /data/adb/modules_update/haotian_peach_fw/preinit 2>/dev/null
ls -la /data/adb/modules_update/haotian_peach_fw/preinit/bin 2>/dev/null
echo
echo "=== firmware"
ls -la /data/adb/modules_update/haotian_peach_fw/firmware 2>/dev/null | head -14
echo
echo "=== metadata now"
df -h /metadata | tail -1
ls -la /metadata | head -20
echo
echo "=== disable flag?"
ls -la /data/adb/modules_update/haotian_peach_fw/disable 2>/dev/null || echo "(not disabled)"
