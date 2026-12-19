#!/system/bin/sh
echo "=== bring wonder0 up"
ip link set wonder0 up 2>&1
echo "rc=$?"
echo
echo "=== set channel 149 (goes through wonder -> qca_cld3 provider)"
iw dev wonder0 set channel 149 2>&1
echo "rc=$?"
sleep 2
echo
echo "=== iw dev wonder0 info"
iw dev wonder0 info 2>&1
echo
echo "=== dmesg (wonder / wondertap / passthrough)"
dmesg | grep -iE 'wonder|wondertap|passthrough' | tail -15
