#!/usr/bin/env python3
"""Compare kCFI type ids for an explicit list of cross-module entry points.

kCFI stores a 32-bit type id 4 bytes before each function body.  If our rebuild
changed a prototype, the id differs and any indirect call from another module
(cnss2 -> qca_cld3 in particular) traps: "Internal error: Oops - CFI".

Usage: cmp-kcfi-named.py <stock.ko> <ours.ko.debug> <name> [<name> ...]
"""
import re
import struct
import subprocess
import sys


def index(path):
    data = open(path, "rb").read()
    secs = {}
    for line in subprocess.check_output(["readelf", "-SW", path], text=True).splitlines():
        m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+(\S+)\s+([0-9a-f]+)\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
        if m:
            secs[int(m.group(1))] = (m.group(2), int(m.group(4), 16), int(m.group(5), 16))
    out = {}
    for line in subprocess.check_output(["readelf", "-sW", path], text=True,
                                        errors="replace").splitlines():
        p = line.split()
        if len(p) < 8 or p[3] != "FUNC":
            continue
        try:
            addr, ndx = int(p[1], 16), int(p[6])
        except (ValueError, IndexError):
            continue
        if ndx not in secs:
            continue
        _, saddr, soff = secs[ndx]
        off = soff + (addr - saddr)
        if off >= 4:
            out[p[7]] = struct.unpack("<I", data[off - 4:off])[0]
    return out


def main():
    stock, ours, names = sys.argv[1], sys.argv[2], sys.argv[3:]
    a, b = index(stock), index(ours)
    print("%-42s %10s %10s  %s" % ("function", "stock", "ours", "verdict"))
    bad = 0
    for n in names:
        x, y = a.get(n), b.get(n)
        if x is None or y is None:
            print("%-42s %10s %10s  %s" % (n, "-" if x is None else "0x%08x" % x,
                                           "-" if y is None else "0x%08x" % y,
                                           "missing"))
            continue
        ok = x == y
        bad += not ok
        print("%-42s 0x%08x 0x%08x  %s" % (n, x, y, "ok" if ok else "*** MISMATCH"))
    print("\n%d/%d mismatched" % (bad, len(names)))


if __name__ == "__main__":
    main()
