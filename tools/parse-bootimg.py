#!/usr/bin/env python3
"""Locate the kernel payload inside an Android boot image and report its format."""
import struct
import sys

path = sys.argv[1]
data = open(path, "rb").read()
print(f"file size: {len(data)} (0x{len(data):x})")

magic = data[:8]
print("magic:", magic)
if magic != b"ANDROID!":
    sys.exit("not an Android boot image")

kernel_size, ramdisk_size, os_version, header_size = struct.unpack_from("<IIII", data, 8)
header_version = struct.unpack_from("<I", data, 40)[0]
print(f"kernel_size   = {kernel_size} (0x{kernel_size:x})")
print(f"ramdisk_size  = {ramdisk_size} (0x{ramdisk_size:x})")
print(f"os_version    = 0x{os_version:x}")
print(f"header_size   = {header_size}")
print(f"header_version= {header_version}")

# kernel payload follows a page-aligned header block
page = 4096
koff = (header_size + page - 1) // page * page
if header_version >= 4:
    # v4: header + vendor ramdisk table, kernel still page aligned after header
    koff = (header_size + page - 1) // page * page
print(f"kernel offset = {koff} (0x{koff:x})")

k = data[koff:koff + kernel_size]
print(f"kernel bytes  = {len(k)}")
print("first 16 bytes:", k[:16].hex())

# detect compression / Image magic
if k[:2] == b"\x1f\x8b":
    print("format: gzip")
elif k[:4] == b"\x02\x21\x4c\x18" or k[:4] == b"\x04\x22\x4d\x18":
    print("format: lz4")
elif k[:4] == b"\x28\xb5\x2f\xfd":
    print("format: zstd")
else:
    img_magic = struct.unpack_from("<I", k, 0x38)[0] if len(k) > 0x40 else 0
    print(f"Image magic @0x38 = 0x{img_magic:08x} "
          f"({'ARM64 Image' if img_magic == 0x644d5241 else 'unknown'})")

out = path.replace(".img", ".kernel.bin")
open(out, "wb").write(k)
print("wrote", out)
