#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
K=/mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko

echo "=== relocations referencing the NAN callbacks (proves ops table entries) ==="
"$CL/llvm-readelf" -r "$K" 2>/dev/null | grep -E 'wlan_hdd_cfg80211_(start|stop)_nan|wlan_hdd_cfg80211_(add|del)_nan_func' | sed 's/^/  /' | head -8

echo
echo "=== does the driver write nan_supported_bands (0x590)? search for 'mov w?, #0x21' near strb ==="
"$CL/llvm-objdump" -d --no-show-raw-insn "$K" 2>/dev/null | grep -n -B2 -A2 'strb.*#0x590' | head -20
