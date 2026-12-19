#!/system/bin/sh
echo "=== where is amss20.bin"
for d in /vendor/firmware /vendor/firmware_mnt/image /firmware/image /system/etc/firmware /odm/firmware; do
	[ -e "$d/amss20.bin" ] && ls -la "$d/amss20.bin"
done
echo
echo "=== search (bounded)"
find /vendor/firmware /vendor/firmware_mnt /firmware -maxdepth 2 -name 'amss*.bin' 2>/dev/null | head
echo
echo "=== firmware_class path parameter (what preinit overrides)"
cat /sys/module/firmware_class/parameters/path 2>/dev/null
echo "(empty above = default search order)"
echo
echo "=== board-data / aux files present?"
ls /vendor/firmware 2>/dev/null | grep -E 'bd_|aux_ucode|amss' | head -10
