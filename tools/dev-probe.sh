#!/system/bin/sh
echo "=== uname ==="
uname -a
cat /proc/version
echo
echo "=== release ==="
getprop ro.build.version.release
getprop ro.build.version.sdk
getprop ro.build.display.id
getprop ro.product.model
getprop ro.product.device
echo
echo "=== root ==="
id
echo
echo "=== manager packages ==="
pm list packages 2>/dev/null | grep -i -E 'abk|kernelsu|sukisu|apatch|magisk|resukisu' 
echo
echo "=== kernel module dirs ==="
for d in /vendor_dlkm/lib/modules /vendor/lib/modules /system/lib/modules /lib/modules; do
  [ -d "$d" ] && { echo "--- $d"; ls "$d" 2>/dev/null | grep -i -E 'qca|cnss|mac80211|cfg80211|wonder' ; }
done
echo
echo "=== stock wlan module info ==="
KO=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko
[ -f "$KO" ] || KO=$(find /vendor_dlkm /vendor -name 'qca_cld3_peach_v2.ko' 2>/dev/null | head -1)
echo "KO=$KO"
[ -n "$KO" ] && { ls -la "$KO"; modinfo "$KO" 2>/dev/null | head -12; }
echo
echo "=== hwid in kallsyms ==="
grep -i 'hwid' /proc/kallsyms 2>/dev/null | head -10
echo "=== get_hw_country_version ==="
grep -i 'hw_country' /proc/kallsyms 2>/dev/null | head -5
echo
echo "=== config.gz ==="
if [ -f /proc/config.gz ]; then
  zcat /proc/config.gz | grep -E '^CONFIG_LOCALVERSION|^CONFIG_MODVERSIONS|^CONFIG_MODULE_SIG|^CONFIG_ARM_SMMU' | head -10
else
  echo "(no /proc/config.gz)"
fi
echo
echo "=== wonder sysctl present? ==="
ls /sys/module/wonder 2>/dev/null || echo "(no wonder module)"
echo
echo "=== loaded wlan modules ==="
lsmod 2>/dev/null | grep -i -E 'qca|cnss|wlan|mac80211|cfg80211' | head -10
