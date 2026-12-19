import struct
import os
import sys

sys.path.insert(0, "/mnt/g/airdrop/tools")
import importlib.util

spec = importlib.util.spec_from_file_location("lp", "/mnt/g/airdrop/tools/lpunpack.py")
lp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lp)

path = os.path.expanduser("~/build/fw-ap/super.img")
img = lp.open_image(path)

print("=== first 6 sparse chunks")
img.f.seek(28)
for i in range(6):
    pos = img.f.tell()
    ctype, _r, csz, tsz = struct.unpack("<HHII", img.f.read(12))
    print("  chunk %d: type=%#x sz=%d total=%d file_off=%d -> out_off=%d"
          % (i, ctype, csz, tsz, pos, img.starts[i]))
    img.f.seek(pos + tsz)

for off in (8192, 12288):
    data = img.read_at(off, 128)
    print("\n=== %d (%d bytes)" % (off, len(data)))
    for i in range(0, 128, 32):
        chunk = data[i:i + 32]
        hexs = " ".join("%02x" % b for b in chunk)
        asc = "".join(chr(b) if 32 <= b < 127 else "." for b in chunk)
        print("  +%03x  %-96s %s" % (i, hexs, asc))
