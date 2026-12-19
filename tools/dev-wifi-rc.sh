#!/system/bin/sh
echo "=== wifi init rc files"
ls /vendor/etc/init/ 2>/dev/null | grep -iE 'wifi|wlan|qca'
echo "--- content:"
for f in /vendor/etc/init/*wifi*; do echo "## $f"; cat "$f" 2>/dev/null; done
echo
echo "=== /vendor/lib/modules?"
ls /vendor/lib/modules 2>/dev/null | head
echo
echo "=== grep state in wifi configs"
grep -rilE 'driver.?state|state.?control|fwpath' /vendor/etc/wifi /vendor/etc/init 2>/dev/null | head -10
