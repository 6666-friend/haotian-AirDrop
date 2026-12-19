import struct
import os
import sys

path = os.path.expanduser("~/build/fw-ap/super.img")
with open(path, "rb") as f:
    hdr = f.read(28)
    (magic, major, minor, fhsz, chsz, blk, total_blks, total_chunks,
     csum) = struct.unpack("<IHHHHIIII", hdr)
    print("magic=%#x v%d.%d file_hdr_sz=%d chunk_hdr_sz=%d blk=%d"
          % (magic, major, minor, fhsz, chsz, blk))
    print("total_blks=%d total_chunks=%d output=%d bytes"
          % (total_blks, total_chunks, total_blks * blk))
    f.seek(fhsz)
    raw = fill = dont = crc = 0
    out = 0
    for i in range(total_chunks):
        h = f.read(12)
        if len(h) < 12:
            print("EOF at chunk %d (offset %d), output so far %d" % (i, f.tell(), out))
            break
        ctype, _r, csz, tsz = struct.unpack("<HHII", h)
        if ctype == 0xCAC1:
            raw += 1
            out += csz * blk
        elif ctype == 0xCAC2:
            fill += 1
            out += csz * blk
        elif ctype == 0xCAC3:
            dont += 1
            out += csz * blk
        elif ctype == 0xCAC4:
            crc += 1
        else:
            print("unknown chunk type %#x at %d" % (ctype, i))
            break
        f.seek(f.tell() - 12 + tsz)
    print("chunks: raw=%d fill=%d dontcare=%d crc=%d  output=%d"
          % (raw, fill, dont, crc, out))
    print("file size:", __import__("os").path.getsize(path))
