#!/system/bin/sh
echo "=== WARNING lines (last 6) ==="
dmesg | grep -a -n 'WARNING:' | tail -6
echo
echo "=== 3 lines of context after each of the last 2 warnings ==="
dmesg | grep -a -A3 'WARNING:' | tail -20
