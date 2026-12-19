#!/system/bin/sh
echo "=== kptr_restrict before ==="
cat /proc/sys/kernel/kptr_restrict 2>/dev/null
echo 0 > /proc/sys/kernel/kptr_restrict 2>/dev/null
echo "=== kptr_restrict after ==="
cat /proc/sys/kernel/kptr_restrict 2>/dev/null
echo
echo "=== symbol addresses ==="
for s in _text mod_sysfs_setup mod_sysfs_init module_kset __arm64_sys_init_module; do
  line=$(grep -E " ${s}$" /proc/kallsyms 2>/dev/null | head -1)
  printf '%-28s %s\n' "$s" "${line:-NOT-FOUND}"
done
echo
echo "=== boot partitions ==="
ls -la /dev/block/by-name/ 2>/dev/null | grep -i -E 'boot|init_boot|vendor_boot' | head -10
echo
echo "=== kernel command line (for kaslr) ==="
cat /proc/cmdline
