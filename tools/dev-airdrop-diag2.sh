#!/system/bin/sh
echo "=== dmesg 210-240s (wonder/xos start)"
dmesg | awk '/^\[ *2[1-4][0-9]\./ {print}' | grep -aiE 'wonder|xos|AWDL|peach_v2.*passthrough|wt_' | head -40
echo
echo "=== all xos/kmsg lines this boot"
dmesg | grep -aiE 'xos|AWDL|mdns|bonjour' | tail -20
echo
echo "=== net ifaces over time (current)"
ip -o link show 2>/dev/null | grep -iE 'wonder|xos' | head
echo
echo "=== logcat mishare window 23:57:15-23:57:40"
logcat -d -b all 2>/dev/null | grep -aE '12-18 23:57:(1[5-9]|[2-3][0-9]|40)' | grep -aiE 'mishare|xos|wonder|awdl|mdns' | head -40
