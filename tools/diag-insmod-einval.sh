#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO="$HOME/build/ko-out/wonder.ko"

echo "=== sections present in built wonder.ko ==="
"$CL/llvm-readelf" -S "$KO" 2>/dev/null | awk '{print $2}' | grep -E '^\.(symtab|strtab|rela|text|modinfo|versions|gnu)' | sort -u

echo
echo "=== rela sections count ==="
"$CL/llvm-readelf" -S "$KO" 2>/dev/null | grep -c '\.rela'

echo
echo "=== module_layout in our __versions? ==="
TMP=$(mktemp)
"$CL/llvm-objcopy" --dump-section __versions="$TMP" "$KO" 2>/dev/null
python3 - "$TMP" <<'PY'
import struct, sys
blob = open(sys.argv[1], "rb").read()
found = {}
for i in range(0, len(blob), 64):
    crc = struct.unpack_from("<Q", blob, i)[0] & 0xFFFFFFFF
    name = blob[i+8:i+64].split(b"\0",1)[0].decode("ascii","replace")
    if name: found[name] = crc
for k in ("module_layout", "printk", "ieee80211_register_hw"):
    print(f"  {k:26s} {('0x%08x' % found[k]) if k in found else 'MISSING'}")
PY
rm -f "$TMP"

echo
echo "=== device value for module_layout (from stock modules) ==="
grep -P '\tmodule_layout\t' "$HOME/build/stock-abi/combined-all.symvers" | head -3

echo
echo "=== plain kernel module from our build for comparison (mac80211.ko we built) ==="
"$CL/llvm-readelf" -S "$HOME/build/out-gki/net/mac80211/mac80211.ko" 2>/dev/null | awk '{print $2}' | grep -E '^\.(symtab|rela)' | sort -u | head -5
