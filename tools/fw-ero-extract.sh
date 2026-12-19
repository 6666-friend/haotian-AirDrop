#!/usr/bin/env bash
# Mount the Samsung EROFS vendor.img with the WSL kernel (it has erofs),
# list /firmware, and pull the WLAN firmware out.
set -u
V=/home/<user>/build/fw-ap/vendor.img
M=/mnt/ero
OUT=/home/<user>/build/fw-ap/s26u-fw
mkdir -p "$M" "$OUT"

echo "=== erofs in /proc/filesystems"
grep -w erofs /proc/filesystems

echo
echo "=== mount"
if ! mountpoint -q "$M"; then
	mount -t erofs -o loop,ro "$V" "$M" || { echo "mount failed"; exit 1; }
fi
echo "mounted"
df -h "$M" | tail -1

echo
echo "=== top level of vendor"
ls "$M" | head -20

echo
echo "=== /firmware"
ls -la "$M/firmware" 2>/dev/null | head -40

echo
echo "=== WLAN-ish entries"
ls -la "$M/firmware" 2>/dev/null | grep -iE 'amss|wlan|wcn|peach|kiwi|mbn|bd_o|regdb|aux_ucode' | head -40
