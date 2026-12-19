#!/system/bin/sh
echo "=== add monitor interface on the wonder phy"
iw phy wonder interface add wonder0 type monitor 2>&1
echo "rc=$?"
sleep 1
echo
echo "=== net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== iw dev"
iw dev 2>&1 | head -20
echo
echo "=== dmesg tail"
dmesg | tail -8
