#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO="$HOME/build/ko-out/qca_cld3_peach_v2.ko"
TMP=$(mktemp)

echo "=== file ==="
ls -la "$KO"
echo
echo "=== sections of interest ==="
"$CL/llvm-readelf" -S "$KO" 2>/dev/null | grep -E '__versions|modinfo|__ksymtab|__kcrctab' | head -10
echo
echo "=== __versions entry count ==="
"$CL/llvm-objcopy" --dump-section __versions="$TMP" "$KO" 2>/dev/null
SZ=$(stat -c%s "$TMP" 2>/dev/null || echo 0)
echo "bytes=$SZ  entries=$((SZ/64))"
echo
echo "=== spot-check CRCs against device values ==="
python3 - "$TMP" <<'PY'
import struct, sys
blob = open(sys.argv[1], "rb").read()
want = {
 "capable": 0xc6cbbc89,
 "dev_open": 0x2db1f9fe,
 "wireless_send_event": 0xce0070a2,
 "get_hw_country_version": 0x1b138c6d,
 "cfg80211_register_netdevice": 0x28ef6805,
}
found = {}
n = 0
for i in range(0, len(blob), 64):
    crc = struct.unpack_from("<Q", blob, i)[0] & 0xFFFFFFFF
    name = blob[i+8:i+64].split(b"\0", 1)[0].decode("ascii", "replace")
    if name:
        found[name] = crc
        n += 1
print(f"parsed {n} version entries")
for k, v in want.items():
    got = found.get(k)
    ok = "MATCH" if got == v else ("MISSING" if got is None else f"MISMATCH got 0x{got:08x}")
    print(f"  {k:30s} expect 0x{v:08x}  {ok}")
PY
rm -f "$TMP"

echo
echo "=== vermagic / name / depends ==="
modinfo "$KO" 2>/dev/null | grep -E 'vermagic|^name|^depends|^license'
