#!/system/bin/sh
set -u
D=/data/local/tmp/stko
mkdir -p $D
MODS="qca_cld3_peach_v2 cnss2 cnss_nl cnss_prealloc cnss_utils cfg80211 mac80211 ipam qcom_iommu_util qcom_va_minidump rproc_qcom_common qmi_helpers hwid"
for m in $MODS; do
  f=""
  for d in /vendor_dlkm/lib/modules /vendor/lib/modules /system/lib/modules; do
    [ -f "$d/$m.ko" ] && { f="$d/$m.ko"; break; }
  done
  if [ -n "$f" ]; then
    cp -f "$f" "$D/$m.ko" 2>/dev/null && echo "OK   $m <- $f"
  else
    echo "MISS $m"
  fi
done
echo
echo "=== where is hwid.ko ? ==="
find /vendor_dlkm /vendor /system -name 'hwid.ko' 2>/dev/null | head -3
echo
ls -la $D
