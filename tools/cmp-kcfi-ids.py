#!/usr/bin/env python3
"""Compare kCFI type ids of every function that exists in both the stock
module and our rebuilt one.

Both kernels/modules were built with clang r510928 and kCFI enabled, and kCFI
stores a 32-bit type id immediately before each function body.  If the two ids
differ, the prototype changed between Xiaomi's qcacld and the tree we build
from -- which means any indirect call across the module boundary (cnss2 ->
qca_cld3, cfg80211 -> driver, ...) will trap with
"Internal error: Oops - CFI:" and panic the device.

Usage: cmp-kcfi-ids.py <stock.ko> <ours.ko.debug>
"""
import re
import struct
import subprocess
import sys


def sections(path):
    out = subprocess.check_output(["readelf", "-SW", path], text=True)
    secs = {}
    for line in out.splitlines():
        m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+(\S+)\s+([0-9a-f]+)\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
        if m:
            idx, name, typ, addr, off, size = m.groups()
            if typ in ("PROGBITS", "INIT_ARRAY"):
                secs[int(idx)] = (name, int(addr, 16), int(off, 16), int(size, 16))
    return secs


def functions(path):
    """name -> (type_id or None, size)."""
    data = open(path, "rb").read()
    secs = sections(path)
    out = subprocess.check_output(["readelf", "-sW", path], text=True, errors="replace")
    funcs = {}
    for line in out.splitlines():
        p = line.split()
        if len(p) < 8 or not p[0].endswith(":"):
            continue
        name, typ = p[7], p[3]
        if typ != "FUNC":
            continue
        try:
            addr, size, ndx = int(p[1], 16), int(p[2], 10), int(p[6])
        except (ValueError, IndexError):
            continue
        if ndx not in secs or size == 0:
            continue
        secname, saddr, soff, ssize = secs[ndx]
        if not secname.startswith(".text"):
            continue
        off = soff + (addr - saddr)
        if off < 4 or off > len(data):
            continue
        tid = struct.unpack("<I", data[off - 4:off])[0]
        # a real kCFI id is preceded by something that is not another function
        funcs[name] = (tid, size, secname)
    return funcs


def main():
    stock, ours = sys.argv[1], sys.argv[2]
    a = functions(stock)
    b = functions(ours)
    common = sorted(set(a) & set(b))
    diff = [(n, a[n][0], b[n][0]) for n in common if a[n][0] != b[n][0]]
    print("stock funcs: %d   ours: %d   common: %d   mismatched ids: %d"
          % (len(a), len(b), len(common), len(diff)))
    if not diff:
        return
    print("\n%-55s %10s %10s" % ("function", "stock id", "our id"))
    for n, x, y in diff:
        print("%-55s 0x%08x 0x%08x" % (n, x, y))
    print("\nThese are prototype changes; any of them reached through an")
    print("indirect call from another module will panic with a kCFI Oops.")


if __name__ == "__main__":
    main()
