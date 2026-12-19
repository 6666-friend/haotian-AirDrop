#!/usr/bin/env bash
L=/mnt/g/airdrop/artifacts/device/libwifi-hal.so
echo "=== symbol"
aarch64-linux-gnu-nm -D "$L" 2>/dev/null | grep -i 'change_driver_state\|driver_state\|is_wifi_driver_loaded\|load_driver\|unload_driver' | head
echo
echo "=== disasm wifi_change_driver_state"
aarch64-linux-gnu-objdump -d --no-show-raw-insn "$L" 2>/dev/null | awk '/<_Z24wifi_change_driver_statePKc>:/,/^$/' | head -90
