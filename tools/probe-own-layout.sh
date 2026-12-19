#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== 1. restore primary table = OUR 6.6.118 vmlinux.symvers only (no device override) ==="
cp "$OUT/vmlinux.symvers" "$OUT/Module.symvers"
grep -P '\tmodule_layout\t' "$OUT/Module.symvers" | head -1

echo
echo "=== 2. clean + rebuild probe ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" clean >/dev/null 2>&1 || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" modules 2>&1 | tail -5

"$CL/llvm-strip" --strip-debug "$HOME/build/probe-mod/airdrop_probe.ko" -o "$HOME/build/probe-mod/probe6118.ko"
cp "$HOME/build/probe-mod/probe6118.ko" /mnt/g/airdrop/artifacts/build-6118/probe6118.ko

echo
echo "=== 3. its module_layout CRC ==="
TMP=$(mktemp)
"$CL/llvm-objcopy" --dump-section __versions="$TMP" "$HOME/build/probe-mod/probe6118.ko" 2>/dev/null
python3 - "$TMP" <<'PY'
import struct, sys
b = open(sys.argv[1], "rb").read()
for i in range(0, len(b), 64):
    n = b[i+8:i+64].split(b"\0",1)[0].decode("ascii","replace")
    if n == "module_layout":
        print("  module_layout = 0x%08x" % (struct.unpack_from("<Q", b, i)[0] & 0xFFFFFFFF))
PY
rm -f "$TMP"
modinfo "$HOME/build/probe-mod/probe6118.ko" | grep -E 'vermagic|^name'
