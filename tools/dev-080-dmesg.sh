#!/system/bin/sh
echo "=== dmesg wonder (tail 30)"
dmesg | grep -ai 'wonder' | tail -30
echo
echo "=== dmesg PN / REO"
dmesg | grep -aiE 'PN error|raw PN|raw REO|invalid-peer|reject' | tail -15
echo
echo "=== ifaces / neigh"
ls /sys/class/net | tr '\n' ' '
echo
ip -6 neigh show dev xos0 2>/dev/null
