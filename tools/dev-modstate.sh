#!/system/bin/sh
echo "version: $(grep '^version=' /data/adb/modules/haotian_peach_fw/module.prop)"
echo "status: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "uptime: $(cut -d' ' -f1 /proc/uptime)"
echo "wonder_enable: $(cat /proc/sys/net/wonder/wonder_enable 2>/dev/null)"
echo "wifi: $(cmd wifi status 2>/dev/null | head -1)"
