#!/usr/bin/env bash
set -u
OUT="$HOME/build/out-gki"
DEVTAB="$HOME/build/stock-abi/combined-all.symvers"
PRIMARY="$OUT/Module.symvers"
FINAL="$HOME/build/stock-abi/final.symvers"

python3 - "$PRIMARY" "$DEVTAB" "$FINAL" <<'PY'
import sys

def load(path):
    d = {}
    for line in open(path, errors="replace"):
        f = line.rstrip("\n").split("\t")
        if len(f) < 4:
            continue
        try:
            crc = int(f[0], 16)
        except ValueError:
            continue
        d[f[1]] = (crc, f[2], f[3])
    return d

primary = load(sys.argv[1])
dev     = load(sys.argv[2])

merged = dict(primary)
overlaid = 0
for s, v in dev.items():
    if s in merged and merged[s][0] != v[0]:
        overlaid += 1
    merged[s] = v

lines = [f"0x{c:08x}\t{s}\t{m}\t{e}\t" for s, (c, m, e) in sorted(merged.items())]
text = "\n".join(lines) + "\n"
open(sys.argv[3], "w").write(text)
open(sys.argv[1], "w").write(text)      # make it the single primary table
print(f"primary (gki) : {len(primary)}")
print(f"device        : {len(dev)}")
print(f"merged        : {len(merged)}   overlaid-with-different-crc: {overlaid}")
PY

echo
echo "=== verify primary table now has both worlds ==="
for s in ieee80211_register_hw cfg80211_register_netdevice cnss_register_driver_async_data_cb ipa3_cfg_ep; do
  grep -P "\t${s}\t" "$PRIMARY" | head -1 || echo "$s MISSING"
done
wc -l "$PRIMARY"
