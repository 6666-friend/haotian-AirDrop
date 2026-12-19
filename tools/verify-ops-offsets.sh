#!/usr/bin/env bash
# Static check of struct cfg80211_ops offsets in a built qca_cld3 module.
#
# The device's cfg80211.ko expects (from wiphy_register disassembly):
#   set_mac_acl 0x2a0, start_nan 0x310, stop_nan 0x318, add_nan_func 0x320,
#   del_nan_func 0x328, nan_change_conf 0x330
# A 16-byte-smaller struct (CONFIG_NL80211_TESTMODE off) puts start_nan at 0x300,
# so cfg80211 reads NULL/garbage callbacks and wiphy_register fails with -EINVAL.
#
# Relocations emitted by LLVM are section-relative (".text + <offset>"), so the
# addend is resolved back to the function symbol that lives at that offset.
KO=${1:-/home/<user>/build/ko-out/qca_cld3_peach_v2.ko}
shift || true
python3 - "$KO" "$@" <<'PY'
import bisect
import subprocess
import sys
import re

ko = sys.argv[1]
expect = {}
for a in sys.argv[2:]:
    k, v = a.split("=")
    expect[int(k, 0)] = v

syms = subprocess.check_output(["readelf", "-sW", ko], text=True, errors="replace")
ops = None
by_sec = {}          # section index -> sorted [(value, name)]
for line in syms.splitlines():
    p = line.split()
    if len(p) < 8 or not p[0].endswith(":"):
        continue
    try:
        value, size, ndx = int(p[1], 16), int(p[2], 10), p[6]
    except (ValueError, IndexError):
        continue
    name = p[7]
    if name == "wlan_hdd_cfg80211_ops":
        ops = (value, size)
    if p[3] in ("FUNC", "OBJECT"):
        by_sec.setdefault(ndx, []).append((value, name))
for v in by_sec.values():
    v.sort()

def resolve(sec, addend):
    lst = by_sec.get(sec)
    if not lst:
        return None
    vals = [x[0] for x in lst]
    i = bisect.bisect_right(vals, addend) - 1
    if i >= 0:
        return lst[i][1]
    return None

if ops is None:
    sys.exit("ERROR: wlan_hdd_cfg80211_ops not found")
print("ops: addr=0x%x size=0x%x (%d pointer slots)"
      % (ops[0], ops[1], ops[1] // 8))

# map section name -> index, e.g. ".text" -> "5"
sh = subprocess.check_output(["readelf", "-SW", ko], text=True, errors="replace")
name2idx = {}
for line in sh.splitlines():
    m = re.match(r"\s*\[\s*(\d+)\]\s+(\S+)", line)
    if m:
        name2idx[m.group(2)] = m.group(1)

rel = subprocess.check_output(["readelf", "-rW", ko], text=True, errors="replace")
hits = {}
for line in rel.splitlines():
    p = line.split()
    if len(p) < 5 or not p[2].startswith("R_AARCH64"):
        continue
    try:
        off = int(p[0], 16)
    except ValueError:
        continue
    if not (ops[0] <= off < ops[0] + ops[1]):
        continue
    target, addend = p[4], 0
    if len(p) > 6 and p[5] == "+":
        addend = int(p[6], 16)
    if target.startswith("."):
        sec = name2idx.get(target)
        nm = resolve(sec, addend) if sec else None
        target = nm or "%s+0x%x" % (target, addend)
    hits[off - ops[0]] = target

print("filled slots: %d" % len(hits))
if expect:
    print("\n--- expected device offsets ---")
    ok = True
    for delta in sorted(expect):
        got = hits.get(delta)
        print("  +0x%03x %-20s %s" % (delta, expect[delta],
                                      got if got else "<NULL>"))
        if not got:
            ok = False
    print("\nRESULT: %s" % ("layout matches the device"
                            if ok else "LAYOUT STILL WRONG (16-byte shift?)"))
else:
    print("\n--- all filled slots, ascending ---")
    for delta in sorted(hits):
        print("  +0x%03x  %s" % (delta, hits[delta]))
PY
