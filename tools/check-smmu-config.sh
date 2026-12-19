#!/usr/bin/env bash
set -u
OUT="$HOME/build/out-gki"
echo "=== SMMU/IOMMU related in current .config ==="
grep -E '^CONFIG_(ARM_SMMU|IOMMU_SUPPORT|IOMMU_IO_PGTABLE|ARM_SMMU_V3|QCOM_IOMMU)' "$OUT/.config" | head -20
echo "--- not set ones:"
grep -E '^# CONFIG_(ARM_SMMU|IOMMU_SUPPORT)' "$OUT/.config" | head -10
echo
echo "=== same options in the raw gki_defconfig ==="
grep -E 'SMMU|IOMMU' "$HOME/build/gki-6.6.57/arch/arm64/configs/gki_defconfig" | head -20 || echo "(none in gki_defconfig)"
echo
echo "=== GKI fragments that may carry them ==="
grep -rn 'ARM_SMMU' "$HOME/build/gki-6.6.57/build.config.gki.aarch64" "$HOME/build/gki-6.6.57/build.config.common" 2>/dev/null | head -10 || echo "(none)"
