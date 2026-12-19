#!/bin/bash
DEV=/mnt/g/airdrop/artifacts/device/stko
for m in cfg80211.ko qca_cld3_peach_v2.ko mac80211.ko; do
    echo "===== $m"
    readelf -SW "$DEV/$m" 2>/dev/null | grep -iE '\.BTF' || echo "   (no BTF section)"
done
echo
echo "=== tools"
for t in pahole bpftool llvm-objcopy; do command -v $t >/dev/null && echo "have $t" || echo "missing $t"; done
