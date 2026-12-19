#!/system/bin/sh
echo "version: $(grep '^version=' /data/adb/modules/haotian_peach_fw/module.prop)"
echo "status: $(cat /data/adb/modules/haotian_peach_fw/state/status 2>/dev/null)"
echo "uptime: $(cut -d' ' -f1 /proc/uptime)"
echo "ast_override=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_ast_override 2>/dev/null)"
echo "rate_adaptation=$(cat /sys/module/qca_cld3_peach_v2/parameters/wonder_rate_adaptation 2>/dev/null)"
echo "wonder_enable=$(cat /proc/sys/net/wonder/wonder_enable 2>/dev/null)"
echo "wifi: $(cmd wifi status 2>/dev/null | head -1)"
echo "bw_override param: $(cat /sys/module/wonder/parameters/bw_override 2>/dev/null) (should be empty/gone)"
echo "=== our debug strings in dmesg (should be none)"
dmesg | grep -aE 'Wonder TX comp|wt peer caps|wt-init FAIL|raw RX hdr|raw TX hdr' | head -3
