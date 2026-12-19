#!/usr/bin/env python3
"""Minimal AXML parser: prints elements + attributes, optionally filtering."""
import sys, struct, zipfile, re

apk = sys.argv[1]
z = zipfile.ZipFile(apk)
data = z.read("AndroidManifest.xml")
buf = data
pos = 0
strs = []
resmap = None

def u16(p):
    return struct.unpack_from("<H", buf, p)[0]
def u32(p):
    return struct.unpack_from("<I", buf, p)[0]

typ, hsz, size = struct.unpack_from("<HHI", buf, 0)
assert typ == 0x0003, hex(typ)
p = hsz
while p < size:
    t, hs, sz = struct.unpack_from("<HHI", buf, p)
    if t == 0x0001:  # string pool
        cnt, style, flags, sstart, ststart = struct.unpack_from("<IIIII", buf, p + 8)
        utf8 = flags & (1 << 8)
        offs = [u32(p + 28 + 4 * i) for i in range(cnt)]
        base = p + sstart
        for o in offs:
            q = base + o
            if utf8:
                # utf16 len (1-2 bytes) then utf8 len (1-2 bytes)
                b = buf[q]
                q += 2 if b & 0x80 else 1
                b = buf[q]
                if b & 0x80:
                    n = ((b & 0x7F) << 8) | buf[q + 1]
                    q += 2
                else:
                    n = b
                    q += 1
                strs.append(buf[q:q + n].decode("utf-8", "replace"))
            else:
                n = u16(q)
                q += 2
                if n & 0x8000:
                    n = ((n & 0x7FFF) << 16) | u16(q)
                    q += 2
                strs.append(buf[q:q + 2 * n].decode("utf-16-le", "replace"))
    elif t == 0x0180:
        cnt = (sz - hs) // 4
        resmap = [u32(p + hs + 4 * i) for i in range(cnt)]
    elif t == 0x0102:  # start element
        ns, name = struct.unpack_from("<II", buf, p + hs)
        astart, asize, acnt, _, _, _ = struct.unpack_from("<HHHHHH", buf, p + hs + 8)
        attrs = []
        ap = p + hs + astart
        for i in range(acnt):
            ans, aname, araw, vsz, res0, dtype, dval = struct.unpack_from("<IIIHBBi", buf, ap)
            attrs.append((strs[ans] if ans != 0xFFFFFFFF else "", strs[aname], araw, dtype, dval))
            ap += asize
        nm = strs[name]
        if nm in ("activity", "activity-alias", "service", "provider", "receiver", "manifest", "application", "intent-filter", "action", "data", "category"):
            line = "ELEM %s" % nm
            for a in attrs:
                if a[1] in ("name", "targetActivity", "exported", "enabled", "action", "scheme", "mimeType", "priority", "launchMode"):
                    val = ""
                    if a[2] != 0xFFFFFFFF:
                        val = repr(strs[a[2]])
                    elif a[3] == 0x03:
                        val = repr(strs[a[4]])
                    else:
                        val = str(a[4]) if a[4] != 0xFFFFFFFF else ""
                    line += " %s=%s" % (a[1], val)
            print(line)
    p += sz
