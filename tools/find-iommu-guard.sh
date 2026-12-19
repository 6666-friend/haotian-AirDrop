#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
cd "$Q" || exit 1
echo "=== occurrences ==="
grep -rn 'qdf_iommu_domain_get_attr' --include=*.h --include=*.c . 2>/dev/null | head -10
echo
HDR=$(grep -rl 'qdf_iommu_domain_get_attr' --include=*.h . 2>/dev/null | head -1)
echo "=== header: $HDR ==="
[ -n "$HDR" ] && grep -n -B15 'qdf_iommu_domain_get_attr' "$HDR" | head -45
echo
echo "=== qdf iommu header guards ==="
find . -name 'qdf_iommu*' 2>/dev/null | head
for f in $(find . -name 'qdf_iommu*.h' 2>/dev/null); do
  echo "--- $f"
  grep -n '#if\|#endif\|CONFIG_' "$f" | head -20
done
