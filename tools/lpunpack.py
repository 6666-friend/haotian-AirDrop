#!/usr/bin/env python3
"""Minimal Android dynamic-partition (super.img) extractor.

Handles both raw and **sparse** super images and never loads the image into
memory: all access goes through read_at(offset, length).  We only need one
partition (vendor) out of a 22 GB Samsung super.img, and neither lpunpack nor
liblp exists on this machine.

Usage:
  lpunpack.py --list super.img
  lpunpack.py --extract vendor super.img vendor.img
"""
import bisect
import struct
import sys

RESERVED = 4096
GEOM_MAGIC = 0x616C4467
META_MAGIC = 0x414C5030

SPARSE_MAGIC = 0xED26FF3A
CHUNK_RAW = 0xCAC1
CHUNK_FILL = 0xCAC2
CHUNK_DONT_CARE = 0xCAC3
CHUNK_CRC32 = 0xCAC4

PART_ENTRY = 36 + 4 * 4
EXTENT_ENTRY = 8 + 4 + 8 + 4
BLOCKDEV_ENTRY = 8 + 8 + 4 + 8 + 36 + 4
COPY_CHUNK = 8 << 20


class RawImage:
    def __init__(self, path):
        self.f = open(path, "rb")
        self.size = self.f.seek(0, 2)
        self.kind = "raw"

    def read_at(self, off, n):
        self.f.seek(off)
        return self.f.read(n)


class SparseImage:
    def __init__(self, path):
        self.f = open(path, "rb")
        (magic, _major, _minor, fhsz, _chsz, blk, total_blks,
         total_chunks, _csum) = struct.unpack("<IHHHHIIII", self.f.read(28))
        if magic != SPARSE_MAGIC:
            raise ValueError("not sparse")
        self.blk = blk
        self.kind = "sparse"
        self.size = total_blks * blk
        self.f.seek(fhsz)
        self.starts, self.items = [], []
        out = 0
        for _ in range(total_chunks):
            ctype, _r, csz, tsz = struct.unpack("<HHII", self.f.read(12))
            payload = self.f.tell()
            self.starts.append(out)
            if ctype == CHUNK_RAW:
                self.items.append(("raw", out, csz * blk, payload))
                out += csz * blk
            elif ctype == CHUNK_FILL:
                self.items.append(("fill", out, csz * blk, self.f.read(4)))
                out += csz * blk
            elif ctype == CHUNK_DONT_CARE:
                self.items.append(("zero", out, csz * blk, None))
                out += csz * blk
            elif ctype != CHUNK_CRC32:
                raise ValueError("bad sparse chunk type %#x" % ctype)
            self.f.seek(payload + tsz - 12, 0)

    def read_at(self, off, n):
        out = bytearray()
        while n > 0:
            i = bisect.bisect_right(self.starts, off) - 1
            kind, start, length, arg = self.items[i]
            delta = off - start
            take = min(n, length - delta)
            if kind == "raw":
                self.f.seek(arg + delta)
                out += self.f.read(take)
            elif kind == "fill":
                out += (arg * ((take + 3) // 4))[:take]
            else:
                out += b"\0" * take
            off += take
            n -= take
        return bytes(out)


def open_image(path):
    with open(path, "rb") as f:
        head = f.read(4)
    if struct.unpack("<I", head)[0] == SPARSE_MAGIC:
        return SparseImage(path)
    return RawImage(path)


def rd_table(img, base, desc_off, num, size):
    data = img.read_at(base + desc_off, num * size)
    return [data[i * size:(i + 1) * size] for i in range(num)]


def parse(path):
    img = open_image(path)
    print("image: %s, %d bytes (%s)" % (path, img.size, img.kind))

    g = img.read_at(RESERVED, 52)
    magic = struct.unpack_from("<I", g, 0)[0]
    if magic != GEOM_MAGIC:
        sys.exit("not a super image: geometry magic %#x" % magic)
    meta_max, slot_count, logical_bs = struct.unpack_from("<III", g, 40)
    print("geometry: metadata_max_size=%d slots=%d logical_block_size=%d"
          % (meta_max, slot_count, logical_bs))

    meta_off = RESERVED * 2
    meta = img.read_at(meta_off, meta_max)
    hmagic, major, minor, hsize = struct.unpack_from("<IHHI", meta, 0)
    if hmagic != META_MAGIC:
        meta_off = RESERVED * 3
        meta = img.read_at(meta_off, meta_max)
        hmagic, major, minor, hsize = struct.unpack_from("<IHHI", meta, 0)
        if hmagic != META_MAGIC:
            sys.exit("bad metadata magic %#x" % hmagic)
    print("metadata: v%d.%d header_size=%d" % (major, minor, hsize))

    base = meta_off + hsize
    # LpMetadataHeader keeps four LpMetadataTableDescriptor records
    # {offset,num_entries,entry_size}.  Older metadata (v1.0) puts them right
    # after the 24-byte fixed part; Android 14+ metadata (v10.x, header_size
    # 256) pads the fixed part to 80 bytes.  Pick whichever set looks sane:
    # partition entries are 52 bytes, block-device entries are 64 bytes.
    def descs(at):
        return [struct.unpack_from("<III", meta, at + 12 * i) for i in range(4)]

    tensors = None
    for at in (24, 80):
        d = descs(at)
        if d[0][2] == PART_ENTRY and d[0][1] >= 1 and d[3][1] >= 1:
            tensors = (d, at)
            break
    if tensors is None:
        sys.exit("cannot locate the metadata table descriptors")
    d, at = tensors
    (p_off, p_num, p_size), (e_off, e_num, e_size), \
        (g_off, g_num, g_size), (b_off, b_num, b_size) = d
    print("descriptors at +%d" % at)
    print("partitions=%d extents=%d block_devices=%d" % (p_num, e_num, b_num))

    for b in rd_table(img, base, b_off, b_num, b_size):
        size = struct.unpack_from("<Q", b, 24)[0]
        name = b[32:68].split(b"\0")[0].decode() or "(super)"
        print("block device: %-10s %d bytes" % (name, size))

    parts = []
    for p in rd_table(img, base, p_off, p_num, p_size):
        name = p[0:36].split(b"\0")[0].decode()
        attrs, first, num, _group = struct.unpack_from("<IIII", p, 36)
        parts.append((name, first, num, attrs))

    extents = [struct.unpack_from("<QIQI", e, 0)
               for e in rd_table(img, base, e_off, e_num, e_size)]
    return img, parts, extents


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)

    if sys.argv[1] == "--list":
        img, parts, extents = parse(sys.argv[2])
        print("\n%-24s %14s  %s" % ("partition", "bytes", "extents"))
        for name, first, num, _attrs in parts:
            total = sum(extents[i][0] for i in range(first, first + num)) * 512
            print("%-24s %14d  %d" % (name, total, num))
        return

    if sys.argv[1] == "--extract":
        name, src, dst = sys.argv[2], sys.argv[3], sys.argv[4]
        img, parts, extents = parse(src)
        for pname, first, num, _attrs in parts:
            if pname != name:
                continue
            total = sum(extents[i][0] for i in range(first, first + num)) * 512
            done = 0
            next_report = 512 << 20
            with open(dst, "wb") as f:
                for i in range(first, first + num):
                    sectors, ttype, tdata, _src = extents[i]
                    left = sectors * 512
                    off = tdata * 512
                    while left:
                        n = min(left, COPY_CHUNK)
                        f.write(b"\0" * n if ttype else img.read_at(off, n))
                        off += n
                        left -= n
                        done += n
                        if done >= next_report:
                            print("  %d / %d MB" % (done >> 20, total >> 20), flush=True)
                            next_report += 512 << 20
            print("wrote %s (%d bytes)" % (dst, total))
            return
        sys.exit("partition %r not found" % name)

    sys.exit(__doc__)


if __name__ == "__main__":
    main()
