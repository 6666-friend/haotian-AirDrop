#!/system/bin/sh
echo "=== grep amss20 count: $(dmesg | grep -ac amss20)"
dmesg | grep -ai amss20 | head -10
echo
echo "=== cnss download lines (7s)"
dmesg | grep -a 'cnss:' | grep -ai 'download\|amss\|fw\|version' | head -15
echo
echo "=== lines 6.9-7.2s (raw window)"
dmesg | awk '$1 ~ /^\[/ {t=$1} t ~ /6\.9|6\.95|7\.0|7\.05|7\.1|7\.15/ {print}' | grep -a -iE 'cnss|firmware|amss' | head -20
echo
echo "=== amss loaded from our path? (ueventd direct lines)"
dmesg | grep -a 'peach!amss20' | head -5
