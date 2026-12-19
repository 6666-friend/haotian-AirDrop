#!/usr/bin/env python3
import sys
path = sys.argv[1]
data = open(path, "rb").read()
print(f"size={len(data)} 0x{len(data):x}")
print("head:", data[:64].hex())
for magic, name in ((b"ANDROID!", "boot magic"), (b"\x1f\x8b\x08", "gzip"),
                    (b"\x28\xb5\x2f\xfd", "zstd"), (b"ARM\x64", "arm64 Image magic"),
                    (b"UNCOMPRESSED_IMG", "uncompressed"), (b"\x02\x21\x4c\x18", "lz4 legacy"),
                    (b"\x04\x22\x4d\x18", "lz4 frame")):
    off = data.find(magic)
    print(f"{name:20s} first at {off} (0x{off:x})" if off >= 0 else f"{name:20s} not found")
# dump a few nonzero regions
import itertools
nz = [(i, data[i]) for i in range(0, min(len(data), 200000)) if data[i] != 0][:20]
print("first non-zero bytes:", nz[:10])
