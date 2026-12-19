#!/usr/bin/env bash
set -eu
OUT=/mnt/g/airdrop/src-snapshot
mkdir -p "$OUT"
cd /home/<user>/build
echo "=== packing wlan-popsicle source"
tar --exclude='*.o' --exclude='*.cmd' --exclude='*.ko' --exclude='*.mod' \
    --exclude='*.mod.c' --exclude='*.a' --exclude='*.symvers' --exclude='*.d' \
    --exclude='.tmp*' --exclude='*.su' --exclude='*.gcno' \
    -czf "$OUT/wlan-popsicle-src.tar.gz" wlan-popsicle
ls -la "$OUT/wlan-popsicle-src.tar.gz"
echo "=== packing wonder-6.6 source"
tar --exclude='*.o' --exclude='*.cmd' --exclude='*.ko' --exclude='*.mod' \
    --exclude='*.mod.c' --exclude='*.symvers' --exclude='*.a' \
    -czf "$OUT/wonder-6.6-src.tar.gz" wonder-6.6
ls -la "$OUT/wonder-6.6-src.tar.gz"
echo "=== packing MiAirDrop reference"
tar --exclude='.git' --exclude='*.o' \
    -czf "$OUT/miairdrop-ref-src.tar.gz" miairdrop-ref
ls -la "$OUT/miairdrop-ref-src.tar.gz"
