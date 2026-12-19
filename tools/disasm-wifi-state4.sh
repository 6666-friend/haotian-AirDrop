#!/usr/bin/env bash
L=/mnt/g/airdrop/artifacts/device/libwifi-hal.so
aarch64-linux-gnu-objdump -d --no-show-raw-insn --start-address=0x8f510 --stop-address=0x8f810 "$L" 2>/dev/null | sed -n '1,200p'
