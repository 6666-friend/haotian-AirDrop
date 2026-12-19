#!/system/bin/sh
set -u
D=/data/local/tmp/stko
mkdir -p $D
MODS="qca_cld3_peach_v2 qca_cld3_peach qca_cld3_wcn7750 qca_cld3_kiwi_v2 cnss2 cnss_nl cnss_prealloc cnss_utils cfg80211 mac80211 ipam ipanetm qcom_va_minidump rproc_qcom_common qmi_helpers wlan_firmware_service rmnet_core rmnet_wlan msm_kgsl msm_drm mca_common bootmonitor"
for m in $MODS; do
  for d in /vendor_dlkm/lib/modules /vendor/lib/modules; do
    if [ -f "$d/$m.ko" ]; then cp -f "$d/$m.ko" "$D/$m.ko" 2>/dev/null; break; fi
  done
done
ls -la $D | tail -25
echo
echo "total:"
du -sh $D
