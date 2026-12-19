#!/usr/bin/env python3
from pathlib import Path
b = Path("/mnt/g/airdrop/artifacts/device/libwifi-hal.so").read_bytes()
for off in (0x1c1bc, 0x1f2bc, 0x1f7e1, 0x1b7b, 0x1b7e, 0x1aa94, 0x1f7e1):
    end = b.find(b"\0", off)
    print(hex(off), b[off:end])
