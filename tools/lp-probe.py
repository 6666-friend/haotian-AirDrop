import struct
import os
import sys

sys.path.insert(0, "/mnt/g/airdrop/tools")
import importlib.util

spec = importlib.util.spec_from_file_location("lp", "/mnt/g/airdrop/tools/lpunpack.py")
lp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lp)

img = lp.open_image(os.path.expanduser("~/build/fw-ap/super.img"))
print("image size:", img.size, img.kind)

g = img.read_at(4096, 52)
magic, ssize = struct.unpack_from("<II", g, 0)
print("geom magic=%#x struct_size=%d" % (magic, ssize))
print("checksum[0:8]:", g[8:16].hex())
meta_max, slot_count, lbs = struct.unpack_from("<III", g, 40)
print("metadata_max_size=%d slot_count=%d logical_block_size=%d" % (meta_max, slot_count, lbs))

for off in (8192, 4096 * 3):
    head = img.read_at(off, 64)
    print("bytes at %d: %s" % (off, head[:48].hex()))
    m = struct.unpack_from("<I", head, 0)[0]
    if m == lp.META_MAGIC:
        major, minor, hsize = struct.unpack_from("<HHI", head, 4)
        print("   META magic ok v%d.%d hsize=%d" % (major, minor, hsize))
        p = struct.unpack_from("<III", head, 28)
        e = struct.unpack_from("<III", head, 40)
        b = struct.unpack_from("<III", head, 64 - 0) if False else None
        print("   partitions desc:", p)
        print("   extents desc:   ", e)
