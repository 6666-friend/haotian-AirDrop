#!/usr/bin/env bash
set -u
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
echo "=== where the firmware dir string comes from ==="
grep -rn 'wlan/qca_cld' "$Q" --include=*.c --include=*.h 2>/dev/null | cut -c1-150 | head -10
echo
echo "=== DEVNAME / devname usage in Kbuild ==="
grep -n 'DEVNAME' "$Q/Kbuild" | head -10
echo
echo "=== how hdd builds fw path ==="
grep -rn 'WLAN_FW_DIR\|fw_dir\|dev_name' "$Q/core/hdd/src/wlan_hdd_main.c" 2>/dev/null | grep -i 'fwdir\|fw_dir' | head -10
