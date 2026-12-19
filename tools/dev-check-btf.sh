#!/system/bin/sh
echo "=== BTF available? ==="
ls -la /sys/kernel/btf/ 2>/dev/null | head -8 || echo "(no /sys/kernel/btf)"
echo
echo "=== module signing / protection config ==="
zcat /proc/config.gz 2>/dev/null | grep -E 'DEBUG_INFO_BTF|MODULE_SIG' | head -12
echo
echo "=== module_layout CRC as seen by the kernel's own kallsyms (name only) ==="
grep -c '__crc_module_layout' /proc/kallsyms 2>/dev/null
echo
echo "=== can a stock vendor module be reloaded? (proves module loading works) ==="
modprobe -r mca_log 2>&1 | head -2
lsmod | grep -c mca_log
modprobe mca_log 2>&1 | head -2
lsmod | grep mca_log || echo "(mca_log not present)"
