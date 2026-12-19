#!/system/bin/sh
echo "=== mishare process"
ps -A 2>/dev/null | grep -i mishare | head -3
echo "=== media id"
content query --uri content://media/external/images/media --projection _id 2>/dev/null | tail -1
echo "=== logcat size"
logcat -d -b all 2>/dev/null | wc -l
echo "=== recent mishare log"
logcat -d -b all 2>/dev/null | grep -a 'mishare' | tail -5
