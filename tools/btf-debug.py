#!/usr/bin/env python3
"""Debug: walk the BTF type stream and print the first records that look wrong."""
import struct
import sys

sys.path.insert(0, "/mnt/g/airdrop/tools")
import importlib.util
spec = importlib.util.spec_from_file_location("btf", "/mnt/g/airdrop/tools/btf-dump.py")
btfmod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(btfmod)

blob = btfmod.read_elf_section("/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko", ".BTF")
magic, version, flags, hdr_len = struct.unpack_from("<HBBI", blob, 0)
print("magic %#x version %d flags %#x hdr_len %d" % (magic, version, flags, hdr_len))
type_off, type_len, str_off, str_len = struct.unpack_from("<IIII", blob, 8)
print("type_off %#x type_len %#x str_off %#x str_len %#x blob %#x"
      % (type_off, type_len, str_off, str_len, len(blob)))
types = blob[hdr_len + type_off: hdr_len + type_off + type_len]
strs = blob[hdr_len + str_off: hdr_len + str_off + str_len]

def s(off):
    if off == 0:
        return ""
    if off >= len(strs):
        return "<BAD:%d>" % off
    end = strs.index(b"\0", off)
    return strs[off:end].decode("utf-8", "replace")

EXTRA = {1: lambda v: 4, 3: lambda v: 12, 4: lambda v: v * 12, 5: lambda v: v * 12,
         6: lambda v: v * 8, 13: lambda v: v * 8, 14: lambda v: 4,
         15: lambda v: v * 12, 17: lambda v: 4, 19: lambda v: v * 12}
off = 0
tid = 1
bad = 0
while off + 12 <= len(types):
    name_off, info, size_or_type = struct.unpack_from("<III", types, off)
    vlen = info & 0xFFFF
    kind = (info >> 24) & 0x1F
    kflag = (info >> 31) & 1
    ex = EXTRA.get(kind)
    step = 12 + (ex(vlen) if ex else 0)
    nm = s(name_off)
    if "<BAD" in nm:
        print("DRIFT at tid %d off %#x kind %d kflag %d vlen %d name_off %#x"
              % (tid, off, kind, kflag, vlen, name_off))
        print("   previous 5 records:")
        bad += 1
        if bad > 3:
            break
        break
    if tid < 40 or kind in (4, 5) and nm in ("cfg80211_ops",):
        print("tid %-4d off %#08x kind %-11s kflag %d vlen %-5d size %-8d %s"
              % (tid, off, btfmod.KIND_NAMES.get(kind, "?"), kflag, vlen,
                 size_or_type, nm))
    if tid > 60 and nm not in ("cfg80211_ops",):
        off += step
        tid += 1
        continue
    off += step
    tid += 1
print("ended at off %#x of %#x, types %d" % (off, len(types), tid - 1))
