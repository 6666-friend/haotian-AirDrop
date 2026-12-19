#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle"
echo "=== search whole wlan tree ==="
grep -rn 'qdf_iommu_domain_get_attr' "$W" 2>/dev/null | head -10
echo
echo "=== qdf_iommu files anywhere ==="
find "$W" -name '*qdf_iommu*' 2>/dev/null | head
echo
echo "=== cds_api.c context around 2990-3070 ==="
sed -n '2985,3070p' "$W/qcacld-3.0/core/cds/src/cds_api.c"
echo
echo "=== any iommu_domain_get_attr in gki tree ==="
grep -rn 'iommu_domain_get_attr' "$HOME/build/gki-6.6.57/include" 2>/dev/null | head -5
