#!/usr/bin/env python3
"""Build the haotian WLAN-firmware KernelSU module (preinit-based).

Compiles preinit/fw_select.c for aarch64, checks it is a static ELF, and packs
the module as a flashable zip with the files at the archive root (what the
KernelSU installer expects).

Usage: build-fw-module.py [--no-zip]
"""
import os
import struct
import subprocess
import sys
import zipfile

SRC = "/mnt/g/airdrop/fw-module"
OUT_DIR = "/mnt/g/airdrop/artifacts/fw-module"
CC = "aarch64-linux-gnu-gcc"
STRIP = "aarch64-linux-gnu-strip"

MODULE_FILES = [
    "module.prop",
    "customize.sh",
    "config.sh",
    "post-fs-data.sh",
    "service.sh",
    "sepolicy.rule",
    "controller.sh",
    "xos.rc",
    "preinit/preinit.conf",
    "firmware/README.txt",
    "README.md",
]

# whole trees that go into the zip verbatim (bin/, kmod/)
EXTRA_DIRS = ["bin", "kmod"]


def run(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode:
        sys.exit("%s failed:\n%s\n%s" % (" ".join(cmd), r.stdout, r.stderr))
    return r


def build_fw_select():
    """Build the preinit helper.

    Default: the freestanding, libc-free variant (fw_select_min.c).  It runs
    before SELinux policy loads, so having no runtime at all is the safest.
    Pass --libc to build the upstream-style libc port instead (fw_select.c).
    """
    use_libc = "--libc" in sys.argv
    src_name = "fw_select.c" if use_libc else "fw_select_min.c"
    src = os.path.join(SRC, "preinit", src_name)
    out = os.path.join(SRC, "preinit", "bin", "fw_select")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    flags = ["-static", "-O2", "-Wall", "-Wextra", "-Werror"]
    if not use_libc:
        flags += ["-ffreestanding", "-nostdlib", "-fno-builtin",
                  "-fno-stack-protector", "-fno-asynchronous-unwind-tables"]
    run([CC, *flags, src, "-o", out])
    run([STRIP, "--strip-all", out])
    print("source: %s" % src_name)

    with open(out, "rb") as f:
        head = f.read(20)
    if head[:4] != b"\x7fELF" or head[4] != 2:
        sys.exit("fw_select is not an ELF64")
    if head[18:20] != b"\xb7\x00":  # EM_AARCH64 little-endian
        sys.exit("fw_select is not aarch64 (e_machine=%s)" % head[18:20].hex())
    e_type = struct.unpack_from("<H", head, 16)[0]
    if e_type != 2:
        sys.exit("fw_select is not ET_EXEC (static)")
    size = os.path.getsize(out)
    print("fw_select: aarch64 static ELF, %d bytes" % size)
    return out


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    fw_select = build_fw_select()

    missing = [f for f in MODULE_FILES if not os.path.isfile(os.path.join(SRC, f))]
    if missing:
        sys.exit("missing module files: %s" % ", ".join(missing))

    if "--no-zip" in sys.argv:
        return

    version = "0.1.0"
    for line in open(os.path.join(SRC, "module.prop")):
        if line.startswith("version="):
            version = line.strip().split("=", 1)[1]
    zpath = os.path.join(OUT_DIR, "haotian_peach_fw-%s.zip" % version)

    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for name in MODULE_FILES:
            z.write(os.path.join(SRC, name), name)
        z.write(fw_select, "preinit/bin/fw_select")
        # donor firmware files (amss20.bin and friends) live in firmware/
        fw_dir = os.path.join(SRC, "firmware")
        n_fw = 0
        for root, _dirs, files in os.walk(fw_dir):
            for name in files:
                full = os.path.join(root, name)
                rel = os.path.relpath(full, SRC).replace(os.sep, "/")
                if rel.startswith("firmware/") and rel not in MODULE_FILES:
                    z.write(full, rel)
                    n_fw += 1
        print("firmware files packed: %d" % n_fw)
        # userspace binaries and kernel modules
        for d in EXTRA_DIRS:
            base = os.path.join(SRC, d)
            if not os.path.isdir(base):
                continue
            n = 0
            for root, _dirs, files in os.walk(base):
                for name in files:
                    full = os.path.join(root, name)
                    rel = os.path.relpath(full, SRC).replace(os.sep, "/")
                    z.write(full, rel)
                    n += 1
            print("%s/ packed: %d" % (d, n))
    print("zip: %s (%d bytes)" % (zpath, os.path.getsize(zpath)))


if __name__ == "__main__":
    main()
