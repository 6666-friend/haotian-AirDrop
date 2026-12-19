#!/system/bin/sh
echo "=== WARN/BUG/oops lines since boot (all)"
dmesg | grep -nE 'WARNING:|BUG:|Oops|Call trace' | tail -20
echo
echo "=== count of core.c warns"
dmesg | grep -c 'net/wireless/core.c'
echo
echo "=== wlan0"
ip -o addr show wlan0 2>/dev/null || echo "  no wlan0 addr"
echo
echo "=== scan sanity (iw dev wlan0 scan | head)"
iw dev wlan0 scan 2>&1 | head -12
