#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle"
echo "=== where is ENABLE_SMMU_S1_TRANSLATION set? ==="
grep -rn 'ENABLE_SMMU_S1_TRANSLATION' "$W/qcacld-3.0" 2>/dev/null | head -10
echo
echo "=== matching CONFIG in configs ==="
grep -rn 'SMMU_S1\|IP_FROM_MAC\|SMMU' "$W/qcacld-3.0/configs/sun_gki_peach-v2_defconfig" "$W/qcacld-3.0/configs/sun_consolidate_peach-v2_defconfig" 2>/dev/null | head -10
echo
echo "=== qcacld Kbuild: how configs become -D ==="
grep -n 'ENABLE_SMMU\|ccflags-y.*CONFIG_\|subdir-ccflags' "$W/qcacld-3.0/Kbuild" | head -20
echo
echo "=== two trees: compare qdf_mem.h ==="
ls -la "$W/qca-wifi-host-cmn/qdf/inc/qdf_mem.h" "$W/qcacld-3.0/cmn/qdf/inc/qdf_mem.h" 2>/dev/null
echo "--- cmn has the function?"
grep -c 'qdf_iommu_domain_get_attr' "$W/qcacld-3.0/cmn/qdf/inc/qdf_mem.h" 2>/dev/null || echo 0
echo "--- legacy tree has it?"
grep -c 'qdf_iommu_domain_get_attr' "$W/qca-wifi-host-cmn/qdf/inc/qdf_mem.h" 2>/dev/null || echo 0
