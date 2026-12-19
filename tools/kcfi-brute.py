#!/usr/bin/env python3
"""Brute-force the function prototype whose kCFI type id equals the one the
stock qca_cld3 emitted for pld_pcie_uevent (0x3ebc0611).

Our rebuild produced 0xd7ca499f, so the prototype changed between the qcacld
version Xiaomi compiled and the popsicle tree we build from.  kCFI hashes the
canonical function type, so we can recover the original spelling by compiling
candidates with the same clang and reading the 4 bytes before the entry point.
"""
import itertools
import os
import subprocess
import tempfile

CLANG = (os.path.expanduser("~/build/superproject/prebuilts/clang/host/linux-x86/")
         + "clang-r510928/bin/clang")
TARGET = "0x3ebc0611"

PTRS = ["struct device *", "struct pci_dev *", "void *", "struct platform_device *"]
SECONDS = ["enum cnss_driver_status", "int", "unsigned int", "u32", "enum pld_bus_event"]
RETS = ["void", "int"]

TEMPLATE = """
struct device; struct pci_dev; struct platform_device;
enum cnss_driver_status {{ CNSS_DRIVER_STATUS_A }};
enum pld_bus_event {{ PLD_BUS_EVENT_A }};
typedef unsigned int u32;
__attribute__((noinline)) {ret} f({params}) {{ }}
"""


def typeid_of(ret, params):
    src = TEMPLATE.format(ret=ret, params=", ".join(params))
    with tempfile.TemporaryDirectory() as d:
        c = os.path.join(d, "x.c")
        o = os.path.join(d, "x.o")
        open(c, "w").write(src)
        r = subprocess.run([CLANG, "-target", "aarch64-linux-gnu", "-fsanitize=kcfi",
                            "-O1", "-c", "-o", o, c],
                           capture_output=True, text=True)
        if r.returncode:
            return "compile-error"
        data = open(o, "rb").read()
        # find symbol f
        import re
        syms = subprocess.check_output(["readelf", "-sW", o], text=True)
        addr = None
        secs = {}
        for line in subprocess.check_output(["readelf", "-SW", o], text=True).splitlines():
            m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)\s+(\S+)\s+([0-9a-f]+)\s+([0-9a-f]+)\s+([0-9a-f]+)", line)
            if m:
                secs[int(m.group(1))] = (int(m.group(4), 16), int(m.group(5), 16))
        for line in syms.splitlines():
            p = line.split()
            if len(p) > 7 and p[7] == "f":
                addr, ndx = int(p[1], 16), p[6]
                break
        if addr is None:
            return "no-symbol"
        saddr, soff = secs[int(ndx)]
        off = soff + (addr - saddr)
        import struct
        lo = struct.unpack("<I", data[off - 4:off])[0]
        return "0x%08x" % lo


def main():
    found = []
    for ret in RETS:
        for n in (1, 2, 3):
            for combo in itertools.product(PTRS + SECONDS, repeat=n):
                if n >= 2 and combo[0] in SECONDS and combo[1] in PTRS:
                    continue  # pointer first is the realistic shape
                tid = typeid_of(ret, combo)
                if tid == TARGET:
                    found.append((ret, combo))
                    print("MATCH: %s f(%s)" % (ret, ", ".join(combo)))
    if not found:
        print("no match among %d candidates" % 0)
    else:
        print("\n%d match(es)" % len(found))


if __name__ == "__main__":
    main()
