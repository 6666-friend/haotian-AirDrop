#!/system/bin/sh
B=$(dmesg | wc -l)
iw dev wonder0 vendor send 0x001a11 0x1 08000100611600000600020002000000 2>&1 | head -2
sleep 1
echo "--- new kernel lines after the send:"
dmesg | tail -n +$((B+1)) | head -10
echo "--- any handler message ever:"
dmesg | grep -c 'Invalid attributes\|Missing mandatory'
