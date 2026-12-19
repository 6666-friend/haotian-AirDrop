#!/system/bin/sh
KO=/vendor_dlkm/lib/modules/tfa98xx_dlkm.ko
echo "=== before ==="
lsmod | grep -w tfa98xx_dlkm
echo
echo "=== rmmod ==="
rmmod tfa98xx_dlkm
echo "rc=$?"
lsmod | grep -w tfa98xx_dlkm || echo "(removed)"
echo
echo "=== insmod (stock, signed) ==="
insmod "$KO"
echo "rc=$?"
sleep 1
lsmod | grep -w tfa98xx_dlkm || echo "(NOT reloaded)"
echo
echo "=== dmesg ==="
dmesg | tail -6
