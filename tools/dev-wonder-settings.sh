#!/system/bin/sh
# wonder cached-settings push. iw takes the payload as ONE hex string.
V="iw dev wonder0 vendor send 0x001a11"
$V 0x1 08000100611600000600020002000000 2>&1 | head -3; echo "freq done"
$V 0x2 08000100000000001800020005000100010000000a000200aabbccddeeff0000 2>&1 | head -3; echo "filter done"
$V 0x3 08000100020000000600020002000000080003000100000005000400010000000500050004000000 2>&1 | head -3; echo "rate done"
$V 0x4 07000100434e0000 2>&1 | head -3; echo "reg done"
echo
echo "=== handler-side messages"
dmesg | grep -iE 'Invalid attributes|Missing mandatory|attributes' | tail -8
echo
echo "=== bring wonder0 up"
ip link set wonder0 up 2>&1
echo "rc=$?"
sleep 3
echo "=== net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== dmesg wonder"
dmesg | grep -iE 'wonder' | tail -12
