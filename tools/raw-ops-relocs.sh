#!/usr/bin/env bash
# Print raw relocation lines for the cfg80211_ops slots 0x2f0..0x340 of a module,
# side by side with symbol names, for our build and the stock device module.
python3 - "$@" <<'PY'
import re, subprocess, sys

def probe(ko, label):
    syms = subprocess.check_output(["readelf", "-sW", ko], text=True, errors="replace")
    ops = None
    for line in syms.splitlines():
        p = line.split()
        if len(p) > 7 and p[7] == "wlan_hdd_cfg80211_ops":
            ops = (int(p[1], 16), int(p[2], 10))
    if not ops:
        print("%s: no ops symbol" % label); return
    print("===== %s  ops @0x%x size 0x%x (%d slots)" % (label, ops[0], ops[1], ops[1]//8))
    rel = subprocess.check_output(["readelf", "-rW", ko], text=True, errors="replace")
    for line in rel.splitlines():
        p = line.split()
        if len(p) < 5 or not p[2].startswith("R_AARCH64"):
            continue
        try:
            off = int(p[0], 16)
        except ValueError:
            continue
        d = off - ops[0]
        if 0x2f0 <= d <= 0x340:
            print("   +0x%03x  %s" % (d, line.strip()))

for i in range(1, len(sys.argv)):
    probe(sys.argv[i], sys.argv[i].split("/")[-1])
PY
