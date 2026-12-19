#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== rebuild probe in out-gki ==="
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" clean >/dev/null 2>&1 || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$HOME/build/probe-mod" modules 2>&1 | tail -5

KO="$HOME/build/probe-mod/airdrop_probe.ko"
cp "$KO" "$HOME/build/probe-mod/probe_fresh.ko"
"$CL/llvm-strip" --strip-debug "$HOME/build/probe-mod/probe_fresh.ko" -o "$HOME/build/probe-mod/probe_fresh_s.ko"
cp "$HOME/build/probe-mod/probe_fresh_s.ko" /mnt/g/airdrop/artifacts/build/probe_fresh.ko

echo
echo "=== relocation offsets in .gnu.linkonce.this_module ==="
"$CL/llvm-readelf" -r "$HOME/build/probe-mod/probe_fresh_s.ko" 2>/dev/null | awk '/this_module/{f=1} f&&/R_AARCH64/{print "  " $0}' | head -6

echo
echo "=== expected from device kernel: target_list at 0x5a8, exit at 0x5b8 ==="
echo "=== module_layout CRC ==="
T=$(mktemp)
"$CL/llvm-objcopy" --dump-section __versions="$T" "$HOME/build/probe-mod/probe_fresh_s.ko" 2>/dev/null
python3 - "$T" <<'PY'
import struct, sys
b = open(sys.argv[1], "rb").read()
for i in range(0, len(b), 64):
    n = b[i+8:i+64].split(b"\0",1)[0].decode("ascii","replace")
    if n == "module_layout":
        print("  module_layout = 0x%08x" % (struct.unpack_from("<Q", b, i)[0] & 0xFFFFFFFF))
PY
rm -f "$T"
modinfo "$HOME/build/probe-mod/probe_fresh_s.ko" | grep -E 'vermagic|^name'
