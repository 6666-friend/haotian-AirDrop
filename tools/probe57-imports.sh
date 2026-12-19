#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
K=/mnt/g/airdrop/artifacts/build/probe57.ko
echo "=== probe57 imports ==="
"$CL/llvm-nm" -u "$K" 2>/dev/null
echo "count: $("$CL/llvm-nm" -u "$K" 2>/dev/null | wc -l)"
echo
echo "=== its __versions entries ==="
T=$(mktemp)
"$CL/llvm-objcopy" --dump-section __versions="$T" "$K" 2>/dev/null
python3 - "$T" <<'PY'
import struct, sys
b = open(sys.argv[1], "rb").read()
for i in range(0, len(b), 64):
    crc = struct.unpack_from("<Q", b, i)[0] & 0xFFFFFFFF
    n = b[i+8:i+64].split(b"\0",1)[0].decode("ascii","replace")
    if n: print(f"  0x{crc:08x} {n}")
PY
rm -f "$T"
