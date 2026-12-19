#!/system/bin/sh
echo "=== FORCE_LOAD / MODVERSIONS ==="
zcat /proc/config.gz 2>/dev/null | grep -E 'MODULE_FORCE_LOAD|MODVERSIONS|MODULE_SIG_FORCE|STRICT_MODULE_RWX|MODULE_UNLOAD' 
echo
echo "=== compare the two copies of the wlan module ==="
for f in /vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko /vendor/lib/modules/qca_cld3_peach_v2.ko; do
  echo "--- $f"
  ls -la "$f" 2>/dev/null
  modinfo "$f" 2>/dev/null | grep -E 'vermagic|^name|^depends'
done
echo
echo "=== all vendor module files and their vermagic (first line each) ==="
for f in /vendor_dlkm/lib/modules/*.ko; do
  vm=$(modinfo "$f" 2>/dev/null | sed -n 's/^vermagic: *//p' | head -1)
  printf '%-40s %s\n' "$(basename $f)" "${vm:-?}"
done
echo
echo "=== hwid module file ==="
for d in /vendor_dlkm/lib/modules /vendor/lib/modules /system/lib/modules; do
  ls -la "$d"/hwid.ko 2>/dev/null
done
echo
echo "=== loaded modules count ==="
lsmod 2>/dev/null | wc -l
echo
echo "=== wonder / wondertap symbols in kallsyms ==="
grep -i 'wondertap\|wonder_enable' /proc/kallsyms 2>/dev/null | head -5 || echo "(none)"
echo
echo "=== XOS / airdrop related modules ==="
lsmod 2>/dev/null | grep -i -E 'xos|airdrop|awdl' || echo "(none)"
