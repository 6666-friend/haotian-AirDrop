#!/usr/bin/env python3
"""Split-BTF aware struct layout dumper.

A kernel module's .BTF is "split": its type ids start after the vmlinux base
BTF, and its string offsets are absolute into (base strings + local strings).

Usage:
  btf-dump.py --base vmlinux.btf --module cfg80211.ko [-f] <struct> [<struct> ...]
  btf-dump.py --base vmlinux.btf <struct> ...          # dump from base only
"""
import argparse
import struct

KIND_NAMES = {
    0: "VOID", 1: "INT", 2: "PTR", 3: "ARRAY", 4: "STRUCT", 5: "UNION",
    6: "ENUM", 7: "FWD", 8: "TYPEDEF", 9: "VOLATILE", 10: "CONST",
    11: "RESTRICT", 12: "FUNC", 13: "FUNC_PROTO", 14: "VAR", 15: "DATASEC",
    16: "FLOAT", 17: "DECL_TAG", 18: "TYPE_TAG", 19: "ENUM64",
}
EXTRA = {1: lambda v: 4, 3: lambda v: 12, 4: lambda v: v * 12,
         5: lambda v: v * 12, 6: lambda v: v * 8, 13: lambda v: v * 8,
         14: lambda v: 4, 15: lambda v: v * 12, 17: lambda v: 4,
         19: lambda v: v * 12}


def elf_section(path, name):
    data = open(path, "rb").read()
    if data[:4] != b"\x7fELF":
        return data  # assume raw BTF
    e_shoff = struct.unpack_from("<Q", data, 0x28)[0]
    ent = struct.unpack_from("<H", data, 0x3A)[0]
    num = struct.unpack_from("<H", data, 0x3C)[0]
    sidx = struct.unpack_from("<H", data, 0x3E)[0]
    shstr = struct.unpack_from("<Q", data, e_shoff + sidx * ent + 0x18)[0]
    for i in range(num):
        b = e_shoff + i * ent
        n_off = struct.unpack_from("<I", data, b)[0]
        end = data.index(b"\0", shstr + n_off)
        if data[shstr + n_off:end].decode() == name:
            o = struct.unpack_from("<Q", data, b + 0x18)[0]
            s = struct.unpack_from("<Q", data, b + 0x20)[0]
            return data[o:o + s]
    raise SystemExit("%s: no %s section" % (path, name))


class BTF:
    def __init__(self, blobs):
        """blobs: [(label, raw_btf_bytes)] ordered base-first."""
        self.recs = {}
        self.strs = b""
        self.order = []
        next_id = 1
        for label, blob in blobs:
            magic, ver, flags, hdr_len = struct.unpack_from("<HBBI", blob, 0)
            if magic != 0xEB9F:
                raise SystemExit("%s: bad BTF magic %#x" % (label, magic))
            t_off, t_len, s_off, s_len = struct.unpack_from("<IIII", blob, 8)
            types = blob[hdr_len + t_off: hdr_len + t_off + t_len]
            local_strs = blob[hdr_len + s_off: hdr_len + s_off + s_len]
            self.base_str_len = len(self.strs)
            self.strs += local_strs
            self._walk(types, next_id)
            next_id = max(self.recs) + 1

    def _walk(self, types, start_id):
        off = 0
        tid = start_id
        while off + 12 <= len(types):
            name_off, info, sot = struct.unpack_from("<III", types, off)
            vlen = info & 0xFFFF
            kind = (info >> 24) & 0x1F
            kflag = (info >> 31) & 1
            rec = {"id": tid, "name_off": name_off, "kind": kind, "kflag": kflag,
                   "vlen": vlen, "size": sot, "extra": None}
            ex = EXTRA.get(kind)
            body = off + 12
            if ex:
                rec["extra"] = types[body:body + ex(vlen)]
            self.recs[tid] = rec
            off = body + (ex(vlen) if ex else 0)
            tid += 1

    def name(self, off):
        if off == 0:
            return ""
        end = self.strs.find(b"\0", off)
        if off >= len(self.strs) or end < 0:
            return "<str@%d?>" % off
        return self.strs[off:end].decode("utf-8", "replace")

    def describe(self, tid, depth=0):
        r = self.recs.get(tid)
        if r is None:
            return "void(id %d)" % tid
        k = r["kind"]
        if k == 2:
            return self.describe(r["size"], depth) + " *"
        if k == 8:
            return self.name(r["name_off"])
        if k in (9, 10, 11, 18):
            return self.describe(r["size"], depth)
        if k == 4:
            return "struct " + self.name(r["name_off"])
        if k == 5:
            return "union " + self.name(r["name_off"])
        if k == 1:
            return self.name(r["name_off"])
        if k == 3:
            return "array"
        if k == 7:
            return "fwd " + self.name(r["name_off"])
        return KIND_NAMES.get(k, "?") + " " + self.name(r["name_off"])

    def dump(self, target, use_file_section=False):
        hits = [t for t, r in self.recs.items()
                if r["kind"] in (4, 5) and self.name(r["name_off"]) == target]
        if not hits:
            print("!! %s not found" % target)
            return
        for tid in hits:
            r = self.recs[tid]
            print("=== %s %s  id %d  sizeof=%d (0x%x)  %s"
                  % (KIND_NAMES[r["kind"]], target, tid, r["size"], r["size"],
                     "bitfields" if r["kflag"] else ""))
            ex = r["extra"]
            for i in range(r["vlen"]):
                m_off, m_type, m_bit = struct.unpack_from("<III", ex, i * 12)
                bit = (m_bit & 0xFFFFFF) if r["kflag"] else m_bit
                sz = ""
                if r["kflag"]:
                    hi = (m_bit >> 24) & 0xFF
                    if hi:
                        sz = "  :%d" % hi
                print("   +0x%03x  %-32s %s%s"
                      % (bit // 8, self.name(m_off), self.describe(m_type), sz))
            print()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", help="vmlinux BTF (raw or ELF)")
    ap.add_argument("--module", help="module ELF with .BTF")
    ap.add_argument("structs", nargs="+")
    a = ap.parse_args()
    blobs = []
    if a.base:
        blobs.append(("base", elf_section(a.base, ".BTF")))
    if a.module:
        blobs.append(("module", elf_section(a.module, ".BTF")))
    btf = BTF(blobs)
    print("types: %d  strings: %d bytes" % (len(btf.recs), len(btf.strs)))
    print()
    for s in a.structs:
        btf.dump(s)


if __name__ == "__main__":
    main()
