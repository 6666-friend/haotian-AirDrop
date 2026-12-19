#!/system/bin/sh
echo "=== send GET_CAP (no data)"
iw dev wonder0 vendor send 0x001a11 0x8 2>&1 | head -3
echo
echo "=== send GET_MAC (no data)"
iw dev wonder0 vendor send 0x001a11 0x5 2>&1 | head -3
echo
echo "=== send SET_FREQ with data"
iw dev wonder0 vendor send 0x001a11 0x1 08000100611600000600020002000000 2>&1 | head -3
echo
echo "=== handler messages (last 6 kernel lines)"
dmesg | tail -6
