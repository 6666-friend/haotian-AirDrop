#!/system/bin/sh
# Step A: load wonder.ko only. Does not touch the WLAN driver.
set -u
KO=/data/local/tmp/wonder.ko

echo "=== free space before cleanup ==="
df -h /data | tail -1

rm -rf /data/local/tmp/stko
rm -f /data/local/tmp/allmods.tar /data/local/tmp/dev-probe.sh /data/local/tmp/p2.sh \
      /data/local/tmp/ce.sh /data/local/tmp/ps.sh /data/local/tmp/ps2.sh /data/local/tmp/cl.sh
rm -f /data/local/tmp/cleanup-run.sh

echo "=== after cleanup ==="
df -h /data | tail -1
ls /data/local/tmp

echo
echo "=== wonder already loaded? ==="
lsmod | grep -w wonder || echo "(not loaded)"

echo
echo "=== baseline dmesg marker ==="
echo "AIRDROP-TEST-MARKER" > /dev/kmsg 2>/dev/null || echo "(kmsg marker failed)"

echo
echo "=== insmod wonder.ko ==="
insmod "$KO"
rc=$?
echo "insmod_rc=$rc"

sleep 2

echo
echo "=== lsmod ==="
lsmod | grep -w wonder || echo "(not listed)"

echo
echo "=== /sys/module/wonder ==="
ls /sys/module/wonder 2>/dev/null || echo "(no sysfs entry)"

echo
echo "=== dmesg after marker ==="
dmesg | sed -n '/AIRDROP-TEST-MARKER/,$p' | tail -40
