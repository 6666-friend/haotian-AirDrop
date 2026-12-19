#!/system/bin/sh
echo "=== uptime (still alive?)"
cat /proc/uptime
echo
echo "=== wonder phy"
ls -d /sys/class/ieee80211/*
echo
echo "=== iw phy wonder info (head)"
iw phy wonder info 2>&1 | head -25
echo
echo "=== try to create a wonder interface"
iw phy wonder interface add wonder0 type managed 2>&1
echo "rc=$?"
sleep 2
echo "--- net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== dmesg tail"
dmesg | tail -15
