#!/system/bin/sh
echo "=== net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== dmesg wonder"
dmesg | grep -i wonder | tail -20
echo
echo "=== dmesg hdd/pld passthrough errors (last 20)"
dmesg | grep -iE 'peach_v2.*(wondertap|passthru|vdev|create)' | tail -20
