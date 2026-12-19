#!/usr/bin/env python3
"""Print BTF headers of base vmlinux BTF and a module BTF, and sanity-walk both."""
import struct
import sys

sys.path.insert(0, "/tmp")


def hdr(blob, label):
    magic, version, flags, hdr_len = struct.unpack_from("<HBBI", blob, 0)
    type_off, type_len, str_off, str_len = struct.unpack_from("<IIII", blob, 8)
    print("%-10s magic %#06x ver %d flags %#x hdr_len %d  type_off %#x type_len %#x "
          "str_off %#x str_len %#x  total %#x"
          % (label, magic, version, flags, hdr_len, type_off, type_len,
             str_off, str_len, len(blob)))
    return hdr_len, type_off, type_len, str_off, str_len


def walk(blob, label, start_id=0):
    hdr_len, type_off, type_len, str_off, str_len = hdr(blob, label)
    types = blob[hdr_len + type_off: hdr_len + type_off + type_len]
    strs = blob[hdr_len + str_off: hdr_len + str_off + str_len]
    EXTRA = {1: lambda v: 4, 3: lambda v: 12, 4: lambda v: v * 12,
             5: lambda v: v * 12, 6: lambda v: v * 8, 13: lambda v: v * 8,
             14: lambda v: 4, 15: lambda v: v * 12, 17: lambda v: 4,
             19: lambda v: v * 12}
    off = 0
    n = 0
    maxname = 0
    while off + 12 <= len(types):
        name_off, info, sot = struct.unpack_from("<III", types, off)
        vlen = info & 0xFFFF
        kind = (info >> 24) & 0x1F
        ex = EXTRA.get(kind)
        off += 12 + (ex(vlen) if ex else 0)
        n += 1
        maxname = max(maxname, name_off)
    print("  -> %s: %d records, walked to %#x of %#x, max name_off %d"
          % (label, n, off, len(types), maxname))
    return n


with open("/mnt/g/airdrop/artifacts/device/vmlinux.btf", "rb") as f:
    base = f.read()
nb = walk(base, "base")

mod = open("/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko", "rb").read()
# extract .BTF section
e_shoff = struct.unpack_from("<Q", mod, 0x28)[0]
e_shentsize = struct.unpack_from("<H", mod, 0x3A)[0]
e_shnum = struct.unpack_from("<H", mod, 0x3C)[0]
e_shstrndx = struct.unpack_from("<H", mod, 0x3E)[0]
shstr = struct.unpack_from("<Q", mod, e_shoff + e_shstrndx * e_shentsize + 0x18)[0]
blob = None
for i in range(e_shnum):
    b = e_shoff + i * e_shentsize
    nm_off = struct.unpack_from("<I", mod, b)[0]
    end = mod.index(b"\0", shstr + nm_off)
    nm = mod[shstr + nm_off:end].decode()
    if nm == ".BTF":
        o = struct.unpack_from("<Q", mod, b + 0x18)[0]
        s = struct.unpack_from("<Q", mod, b + 0x20)[0]
        blob = mod[o:o + s]
nm_rec = walk(blob, "module")
print("base records %d + module records %d = %d  (pahole complained about id 149096)"
      % (nb, nm_rec, nb + nm_rec))
