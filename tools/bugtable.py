#!/usr/bin/env python3
"""Decode __bug_table of an arm64 kernel module: map WARN/BUG instruction
addresses to file:line.  Used to identify which cfg80211 check failed.

Usage: bugtable.py <module.ko> [function-name]
Each entry is 12 bytes: s32 bug_addr_disp, s32 file_disp, u16 line, u16 flags.
bug_addr = &entry + 4*0 ... actually bug_addr = entry_addr + bug_addr_disp,
file = entry_addr + file_disp (relative to the entry's own address for both).
"""
import re
import struct
import subprocess
import sys


def sections(path):
    out = subprocess.check_output(["readelf", "-SW", path], text=True)
    secs = {}
    for line in out.splitlines():
        m = re.match(r"\s*\[\s*\d+\]\s+(\S+)\s+(\S+)\s+([0-9a-f]+)\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
        if m:
            name, typ, addr, off, size = m.groups()
            secs[name] = (int(addr, 16), int(off, 16), int(size, 16))
    return secs


def symtab(path):
    out = subprocess.check_output(["readelf", "-sW", path], text=True, errors="replace")
    syms = []
    for line in out.splitlines():
        p = line.split()
        if len(p) < 8 or not p[0].endswith(":"):
            continue
        try:
            value, size = int(p[1], 16), int(p[2], 10)
        except ValueError:
            continue
        syms.append((value, size, p[3], p[7]))
    return syms


def main():
    path = sys.argv[1]
    filt = sys.argv[2] if len(sys.argv) > 2 else None
    data = open(path, "rb").read()
    secs = sections(path)
    syms = symtab(path)

    for secname in ("__bug_table",):
        if secname not in secs:
            sys.exit("no %s" % secname)
    vaddr, off, size = secs["__bug_table"]

    def read_cstr(addr):
        # find section containing addr
        for name, (a, o, sz) in secs.items():
            if a <= addr < a + sz and name != "__bug_table":
                p = o + (addr - a)
                end = data.index(b"\0", p)
                return data[p:end].decode("utf-8", "replace")
        # fall back: string may live in .rodata / .modinfo
        for name in (".rodata.str1.1", ".rodata", ".modinfo", ".rodata.str1.8"):
            if name in secs:
                a, o, sz = secs[name]
                p = o + (addr - a)
                if 0 <= p < len(data):
                    try:
                        end = data.index(b"\0", p)
                        s = data[p:end].decode("utf-8", "replace")
                        if s:
                            return s
                    except ValueError:
                        pass
        return "<@0x%x>" % addr

    entries = []
    for i in range(0, size, 12):
        disp, fdisp, line, flags = struct.unpack_from("<iiHH", data, off + i)
        ent_addr = vaddr + i
        bug_addr = ent_addr + disp
        file_addr = ent_addr + fdisp
        entries.append((bug_addr, read_cstr(file_addr), line, flags))

    print("%s: %d bug entries" % (path, len(entries)))
    shown = 0
    for bug_addr, fname, line, flags in sorted(entries):
        if filt:
            # only entries inside the named function
            fn = [s for s in syms if s[0] <= bug_addr < s[0] + s[1] and s[3] == filt]
            if not fn:
                continue
            base = fn[0][0]
            print("  %s+0x%-5x -> %s:%d" % (filt, bug_addr - base,
                                            fname.split("/")[-1], line))
        else:
            print("  0x%08x %s:%d" % (bug_addr, fname, line))
        shown += 1
        if shown > 400:
            print("  ... truncated")
            break


if __name__ == "__main__":
    main()
