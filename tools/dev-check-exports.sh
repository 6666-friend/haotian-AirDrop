#!/system/bin/sh
echo "=== DYNAMIC_DEBUG on device ==="
zcat /proc/config.gz 2>/dev/null | grep -E 'DYNAMIC_DEBUG'
echo
echo "=== export table entries (__ksymtab_*) ==="
for s in dev_open wireless_send_event __dynamic_pr_debug capable cnss_set_vendor_wonder_priv_data get_hw_country_version; do
  n=$(grep -c "__ksymtab_${s}\b" /proc/kallsyms 2>/dev/null)
  k=$(grep -c "__kstrtab_${s}\b" /proc/kallsyms 2>/dev/null)
  t=$(grep -cE " [TtRr] ${s}$" /proc/kallsyms 2>/dev/null)
  printf '%-36s ksymtab=%s kstrtab=%s defined=%s\n' "$s" "$n" "$k" "$t"
done
echo
echo "=== check the two vmlinux ones specifically ==="
grep -E '__ksymtab_(dev_open|wireless_send_event|__dynamic_pr_debug)' /proc/kallsyms 2>/dev/null | head -6
