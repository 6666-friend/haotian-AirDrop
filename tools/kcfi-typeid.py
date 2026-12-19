#!/usr/bin/env python3
"""Read the kCFI type id clang stored just before a function's entry point.

kCFI emits, immediately before the function body (4-byte aligned):
    .long <type-id>        ; what indirect callers must match
    <function body...>

so dumping the 8 bytes before the symbol tells us the id our build produced.
"""
import re
import struct
import subprocess
import sys


def sections(path):
    out = subprocess.check_output(["readelf", "-SW", path], text=True)
    secs = []
    for line in out.splitlines():
        m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+(\S+)\s+([0-9a-f]+)\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
        if m:
            idx, name, typ, addr, off, size = m.groups()
            secs.append((int(idx), name, int(addr, 16), int(off, 16), int(size, 16)))
    return secs


def main():
    path, symname = sys.argv[1], sys.argv[2]
    data = open(path, "rb").read()
    secs = sections(path)
    syms = subprocess.check_output(["readelf", "-sW", path], text=True,
                                   errors="replace").splitlines()
    target = None
    for line in syms:
        p = line.split()
        if len(p) > 7 and p[7] == symname:
            target = (int(p[1], 16), int(p[2], 10), p[6])
            break
    if not target:
        sys.exit("symbol %s not found" % symname)
    addr, size, ndx = target
    sec = [s for s in secs if s[0] == int(ndx)]
    if not sec:
        sys.exit("section %s not found" % ndx)
    _, name, saddr, soff, ssize = sec[0]
    file_off = soff + (addr - saddr)
    before = data[file_off - 8:file_off]
    at = data[file_off:file_off + 16]
    words = struct.unpack("<II", before)
    print("%s" % path)
    print("  %s  addr=0x%x size=0x%x section=%s" % (symname, addr, size, name))
    print("  8 bytes before : %s" % " ".join("%02x" % b for b in before))
    print("  -> candidate kCFI type id: 0x%08x / 0x%08x" % words)
    print("  first 16 bytes : %s" % " ".join("%02x" % b for b in at))


if __name__ == "__main__":
    main()
