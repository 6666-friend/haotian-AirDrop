import struct
import os
import sys

sys.path.insert(0, "/mnt/g/airdrop/tools")
import importlib.util

spec = importlib.util.spec_from_file_location("lp", "/mnt/g/airdrop/tools/lpunpack.py")
lp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lp)

img = lp.open_image(os.path.expanduser("~/build/fw-ap/super.img"))
for off in (8192, 12288):
    head = img.read_at(off, 96)
    magic = struct.unpack_from("<I", head, 0)[0]
    print("offset %d magic=%#x" % (off, magic))
    if magic == lp.META_MAGIC:
        major, minor, hsize = struct.unpack_from("<HHI", head, 4)
        tsize = struct.unpack_from("<I", head, 16)[0]
        print("  v%d.%d header_size=%d tables_size=%d" % (major, minor, hsize, tsize))
        for name, o in (("partitions", 24), ("extents", 36), ("groups", 48),
                        ("block_devices", 60)):
            d_off, d_num, d_size = struct.unpack_from("<III", head, o)
            print("  %-14s offset=%d num=%d entry_size=%d" % (name, d_off, d_num, d_size))
