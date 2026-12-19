#!/usr/bin/env python3
"""Minimal AXML parser: print every element + attrs (indented)."""
import sys, struct, zipfile

apk = sys.argv[1]
z = zipfile.ZipFile(apk)
data = z.read("AndroidManifest.xml")
buf = data
typ, hsz, size = struct.unpack_from("<HHI", buf, 0)
assert typ == 0x0003
strs = []
p = hsz
depth = 0
while p < size:
    t, hs, sz = struct.unpack_from("<HHI", buf, p)
    if t == 0x0001:
        cnt = struct.unpack_from("<I", buf, p + 8)[0]
        flags = struct.unpack_from("<I", buf, p + 16)[0]
        sstart = struct.unpack_from("<I", buf, p + 20)[0]
        utf8 = flags & (1 << 8)
        base = p + sstart
        for i in range(cnt):
            o = struct.unpack_from("<I", buf, p + 28 + 4 * i)[0]
            q = base + o
            if utf8:
                b = buf[q]; q += 2 if b & 0x80 else 1
                b = buf[q]
                if b & 0x80:
                    n = ((b & 0x7F) << 8) | buf[q + 1]; q += 2
                else:
                    n = b; q += 1
                strs.append(buf[q:q + n].decode("utf-8", "replace"))
            else:
                n = struct.unpack_from("<H", buf, q)[0]; q += 2
                if n & 0x8000:
                    n = ((n & 0x7FFF) << 16) | struct.unpack_from("<H", buf, q)[0]; q += 2
                strs.append(buf[q:q + 2 * n].decode("utf-16-le", "replace"))
    elif t == 0x0102:
        ns, name = struct.unpack_from("<II", buf, p + hs)
        astart, asize, acnt, _, _, _ = struct.unpack_from("<HHHHHH", buf, p + hs + 8)
        attrs = []
        ap = p + hs + astart
        for i in range(acnt):
            ans, aname, araw, vsz, res0, dtype, dval = struct.unpack_from("<IIIHBBi", buf, ap)
            if araw != 0xFFFFFFFF:
                val = strs[araw]
            elif dtype == 0x03:
                val = strs[dval]
            else:
                val = str(dval)
            attrs.append("%s=%s" % (strs[aname], val))
            ap += asize
        print("%s<%s %s>" % ("  " * depth, strs[name], " ".join(attrs)))
        depth += 1
    elif t == 0x0103:
        depth -= 1
    p += sz
