#!/system/bin/sh
echo "=== ucode requests"
dmesg | grep -a ucode | tail -8
echo
echo "=== all peach firmware requests (ueventd naming)"
dmesg | grep -a 'peach!' | tail -12
echo
echo "=== stock peach dir names"
ls /vendor/firmware_mnt/image/peach | head -30
