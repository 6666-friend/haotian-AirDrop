#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
P="$HOME/build/miairdrop-ref/kernel/patches/xiaomi-kernel.patch"

echo "=== qcacld include paths mentioning hwid ==="
grep -n 'hwid' "$Q/Kbuild" | head -10
echo
echo "=== what wlan_cm_roam_fw_sync.c uses from hwid ==="
grep -n 'hwid' "$Q/components/umac/mlme/connection_mgr/core/src/wlan_cm_roam_fw_sync.c" | head -20
echo
echo "=== apply hwid files from xiaomi-kernel.patch into GKI tree ==="
cd "$G" || exit 1
git apply --include='drivers/misc/hwid/*' "$P" 2>&1 && echo "applied hwid set"
ls -la "$G/drivers/misc/hwid/" 2>/dev/null | head

echo
echo "=== expose at device/misc/hwid as qcacld expects ==="
mkdir -p "$G/device/misc/hwid"
cp "$G/drivers/misc/hwid/hwid.h" "$G/device/misc/hwid/hwid.h" 2>/dev/null && echo "copied hwid.h"
ls -la "$G/device/misc/hwid/"
echo
echo "=== hwid.h head ==="
head -40 "$G/device/misc/hwid/hwid.h"
