#!/usr/bin/env python3
"""Verify the faulting instruction address by searching the kernel Image
for the exact code bytes printed in the panic log."""
import struct
import sys

img = open(sys.argv[1], "rb").read()

# from the panic log "Code: 54000740 f9400f28 aa1403e1 aa1603e2 (f9408500)"
words = [0x54000740, 0xf9400f28, 0xaa1403e1, 0xaa1603e2, 0xf9408500]
pat = b"".join(struct.pack("<I", w) for w in words)

offs = []
i = img.find(pat)
while i >= 0 and len(offs) < 10:
    offs.append(i)
    i = img.find(pat, i + 1)

print(f"pattern {pat.hex()}")
for o in offs:
    print(f"  found at image offset 0x{o:x}   (faulting insn at 0x{o+16:x})")
if not offs:
    print("  NOT FOUND")

# also search just the last instruction, to see how common it is
last = struct.pack("<I", 0xf9408500)
cnt = img.count(last)
print(f"\n'f9408500' occurs {cnt} times in the image")
