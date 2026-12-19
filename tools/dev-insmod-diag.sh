#!/system/bin/sh
echo "=== kernel messages mentioning module loading ==="
dmesg | grep -i -E 'wonder|insmod|vermagic|unknown symbol|disagrees|module_layout|invalid module|module verification|key' | tail -40
echo
echo "=== retry insmod, then last 15 lines ==="
insmod /data/local/tmp/wonder.ko
echo "rc=$?"
sleep 1
dmesg | tail -15
