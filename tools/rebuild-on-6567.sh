#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
ABI="$HOME/build/stock-abi"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== merge for 6.6.57 base: vmlinux(6.6.57) + device __versions + device exports ==="
python3 - "$HOME/build/out-vmlinux/vmlinux.symvers" "$ABI/combined-all.symvers" "$ABI/device-exports.symvers" "$OUT/Module.symvers" <<'PY'
import sys
def load(p):
    d = {}
    try: fh = open(p, errors="replace")
    except FileNotFoundError: return d
    for line in fh:
        f = line.rstrip("\n").split("\t")
        if len(f) < 4: continue
        try: crc = int(f[0], 16)
        except ValueError: continue
        d[f[1]] = (crc, f[2], f[3])
    return d

vml, vers, expo = load(sys.argv[1]), load(sys.argv[2]), load(sys.argv[3])
merged = dict(vml); merged.update(vers); merged.update(expo)
lines = [f"0x{c:08x}\t{s}\t{m}\t{e}\t" for s, (c, m, e) in sorted(merged.items())]
open(sys.argv[4], "w").write("\n".join(lines) + "\n")
print(f"vmlinux(6.6.57)={len(vml)} versions={len(vers)} exports={len(expo)} merged={len(merged)}")
for p in ("module_layout", "dev_open", "wireless_send_event", "ieee80211_register_hw"):
    v = merged.get(p)
    print(f"  {p:26s} {('0x%08x' % v[0]) if v else '-':>12}")
PY

echo
echo "=== rebuild probe module on 6.6.57 ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" clean >/dev/null 2>&1 || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" modules 2>&1 | tail -6
"$CL/llvm-strip" --strip-debug "$HOME/build/probe-mod/airdrop_probe.ko" -o "$HOME/build/probe-mod/probe57.ko"
cp "$HOME/build/probe-mod/probe57.ko" /mnt/g/airdrop/artifacts/build/probe57.ko
modinfo "$HOME/build/probe-mod/probe57.ko" | grep -E 'vermagic|^name'
echo
echo "probe module_layout CRC in its __versions:"
TMP=$(mktemp)
"$CL/llvm-objcopy" --dump-section __versions="$TMP" "$HOME/build/probe-mod/probe57.ko" 2>/dev/null
python3 - "$TMP" <<'PY'
import struct, sys
b = open(sys.argv[1], "rb").read()
for i in range(0, len(b), 64):
    n = b[i+8:i+64].split(b"\0",1)[0].decode("ascii","replace")
    if n == "module_layout":
        print("  module_layout = 0x%08x" % (struct.unpack_from("<Q", b, i)[0] & 0xFFFFFFFF))
PY
rm -f "$TMP"
