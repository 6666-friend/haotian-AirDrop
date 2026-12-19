#!/usr/bin/env bash
set -u
OUT="$HOME/build/stock-abi"
VM="$HOME/build/out-vmlinux/vmlinux.symvers"
DEV="$OUT/combined-all.symvers"
RES="$OUT/final.symvers"

echo "=== vmlinux.symvers format sample ==="
head -3 "$VM" | cat -A | cut -c1-120
echo "lines: $(wc -l < "$VM")"

python3 - "$VM" "$DEV" "$RES" <<'PY'
import sys, collections

def load(path, with_ns):
    d = {}
    for line in open(path, errors="replace"):
        line = line.rstrip("\n")
        if not line:
            continue
        f = line.split("\t")
        if len(f) < 4:
            continue
        try:
            crc = int(f[0], 16)
        except ValueError:
            continue
        d[f[1]] = (crc, f[2], f[3])
    return d

vm  = load(sys.argv[1], False)
dev = load(sys.argv[2], True)

inter = set(vm) & set(dev)
same = [s for s in inter if vm[s][0] == dev[s][0]]
diff = [s for s in inter if vm[s][0] != dev[s][0]]

print(f"vmlinux symbols : {len(vm)}")
print(f"device symbols  : {len(dev)}")
print(f"intersection    : {len(inter)}")
print(f"  CRC identical : {len(same)}  ({100.0*len(same)/max(1,len(inter)):.2f}%)")
print(f"  CRC different : {len(diff)}")
if diff:
    print("  first differing symbols:")
    for s in diff[:15]:
        print(f"    {s:40s} vmlinux=0x{vm[s][0]:08x} device=0x{dev[s][0]:08x}")

# merged: device wins, fill gaps from local vmlinux
merged = dict(vm)
merged.update(dev)
lines = []
for s, (crc, mod, exp) in sorted(merged.items()):
    lines.append(f"0x{crc:08x}\t{s}\t{mod}\t{exp}\t")
open(sys.argv[3], "w").write("\n".join(lines) + "\n")
print(f"merged written: {len(lines)} symbols -> {sys.argv[3]}")
for probe in ("dev_open", "wireless_send_event", "__dynamic_pr_debug", "capable"):
    if probe in merged:
        print(f"  {probe:26s} 0x{merged[probe][0]:08x}  src={'device' if probe in dev else 'local-vmlinux'}")
    else:
        print(f"  {probe:26s} MISSING")
PY
