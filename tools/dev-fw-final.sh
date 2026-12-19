#!/system/bin/sh
echo "=== this boot: only the WARN header + first few trace lines"
dmesg | grep -a -n 'WARNING' | head -5
N=$(dmesg | grep -a -n 'WARNING' | head -1 | cut -d: -f1)
[ -n "$N" ] && dmesg | sed -n "${N},$((N+12))p"

echo
echo "=== mention of peach firmware this boot"
dmesg | grep -a 'peach' | grep -aiE 'amss|regdb|bd_o|loading|found' | tail -12

echo
echo "=== was stock /vendor/firmware_mnt used for amss20?"
dmesg | grep -a 'found /vendor/firmware_mnt/image/peach' | head -5
echo "count: $(dmesg | grep -ac 'found /vendor/firmware_mnt/image/peach')"

echo
echo "=== fw version strings anywhere in dmesg"
dmesg | grep -aiE 'fw_ver|firmware version|WLAN\.GNG|QC_IMAGE' | head -8

echo
echo "=== module fw dir"
ls -la /data/adb/modules/haotian_peach_fw/firmware/peach/ 2>/dev/null
