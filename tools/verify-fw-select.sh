#!/usr/bin/env bash
B=/mnt/g/airdrop/fw-module/preinit/bin/fw_select
echo "=== undefined symbols (should be none)"
nm -u "$B" || true
echo
echo "=== entry point and first instructions"
readelf -hW "$B" | grep -E 'Entry|Type|Machine'
aarch64-linux-gnu-objdump -d "$B" | sed -n '/<_start>:/,/^$/p' | head -12
echo
echo "=== sections"
readelf -SW "$B" | awk '$2 ~ /^\./ {printf "%-14s %8s\n", $2, $6}'
echo
echo "=== file size"
ls -la "$B"
