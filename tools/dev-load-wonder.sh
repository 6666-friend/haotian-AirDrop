#!/system/bin/sh
echo "=== is qca_cld3 ours? (lsmod size)"
lsmod | grep qca_cld3

echo
echo "=== insmod wonder"
insmod /data/local/tmp/wonder.ko
echo "rc=$?"
sleep 3
echo
echo "=== lsmod wonder"
lsmod | grep -i wonder || echo "  wonder not loaded"
echo
echo "=== net devices"
ls /sys/class/net | tr '\n' ' '
echo
echo "=== wiphys"
ls -d /sys/class/ieee80211/* 2>/dev/null | tr '\n' ' '
echo
echo "=== dmesg wonder"
dmesg | grep -iE 'wonder' | tail -25
