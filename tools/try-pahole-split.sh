#!/bin/bash
D=/mnt/g/airdrop/artifacts/device
echo "=== pahole version"; pahole --version
echo
echo "=== vmlinux.btf: file type"
ls -la "$D/vmlinux.btf" 2>/dev/null || echo missing
head -c 16 "$D/vmlinux.btf" | od -An -tx1
echo
echo "=== try pahole with btf_base"
pahole --btf_base "$D/vmlinux.btf" -C cfg80211_ops "$D/stko/cfg80211.ko" 2>&1 | head -60
