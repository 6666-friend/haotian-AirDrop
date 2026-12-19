#!/usr/bin/env bash
set -u
OUT="$HOME/build/stock-abi"
DEVTAB="$OUT/combined-all.symvers"
MODTAB="$HOME/build/out-gki/Module.symvers"
RES="$OUT/final.symvers"

python3 - "$DEVTAB" "$MODTAB" "$RES" <<'PY'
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

dev  = load(sys.argv[1])   # device: authoritative
mod  = load(sys.argv[2])   # our GKI build: fills gaps (mac80211/cfg80211 exports)

merged = dict(mod)
before = len(merged)
merged.update(dev)
lines = [f"0x{c:08x}\t{s}\t{m}\t{e}\t" for s, (c, m, e) in sorted(merged.items())]
open(sys.argv[3], "w").write("\n".join(lines) + "\n")
print(f"device table : {len(dev)}")
print(f"gki modules  : {len(mod)}")
print(f"merged       : {len(merged)}  ({len(merged)-before} overlaid from device)")
for p in ("ieee80211_register_hw", "ieee80211_tx_dequeue", "get_wiphy_regdom",
          "cfg80211_register_netdevice", "cnss_register_driver"):
    src = "device" if p in dev else ("gki" if p in mod else "MISSING")
    val = merged.get(p)
    print(f"  {p:32s} {('0x%08x' % val[0]) if val else '-':>12}  {src}")
PY

echo
echo "=== rebuild wonder with final table ==="
sed -i 's|stock-abi/final.symvers|stock-abi/final.symvers|' /mnt/g/airdrop/tools/build-wonder.sh
bash /mnt/g/airdrop/tools/build-wonder.sh 2>&1 | tail -25
