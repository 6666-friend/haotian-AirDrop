#!/usr/bin/env bash
L=/mnt/g/airdrop/artifacts/device/libwifi-hal.so
aarch64-linux-gnu-objdump -d --no-show-raw-insn --start-address=0x91a00 --stop-address=0x91e00 "$L" 2>/dev/null | head -120
