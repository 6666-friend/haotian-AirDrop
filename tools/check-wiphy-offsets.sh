#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
K=/mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko

show() { # $1 symbol
  local s=$1 a
  a=$("$CL/llvm-nm" "$K" 2>/dev/null | awk -v n="$s" '$3==n{print $1; exit}')
  echo "--- $s @ 0x$a"
  [ -z "$a" ] && return
  local start=$((0x$a)) stop=$((0x$a + 0x40))
  "$CL/llvm-objdump" -d --no-show-raw-insn --start-address="$start" --stop-address="$stop" "$K" 2>/dev/null | tail -n +5
}

echo "=== device cfg80211 expects: interface_modes @ wiphy+0x60, nan_supported_bands @ wiphy+0x590 ==="
echo
show wlan_hdd_set_nan_supported_bands
echo
show wlan_hdd_set_nan_if_mode
