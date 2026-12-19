#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
OUT="$HOME/build/stock-abi"
mkdir -p "$OUT"

echo "=== prepare device config ==="
zcat /mnt/g/airdrop/artifacts/device/config.gz > "$OUT/device.config" 2>/dev/null
wc -l "$OUT/device.config"
echo "--- mac80211/cfg80211 lines:"
grep -E 'MAC80211|CFG80211' "$OUT/device.config" | head -12
echo "--- other key lines:"
grep -E '^CONFIG_LOCALVERSION=|ARM_SMMU|^CONFIG_DEBUG_INFO=' "$OUT/device.config" | head -8

export OBJCOPY="$CL/llvm-objcopy"

echo
echo "=== which symbols of our modules are NOT in the device table? ==="
python3 - "$OUT/combined-all.symvers" "$HOME/build/ko-out/qca_cld3_peach_v2.ko" "$HOME/build/ko-out/wonder.ko" <<'PY'
import struct, subprocess, sys, os, tempfile

dev = set()
for line in open(sys.argv[1], errors="replace"):
    f = line.rstrip("\n").split("\t")
    if len(f) >= 4:
        dev.add(f[1])

objcopy = os.environ.get("OBJCOPY", "objcopy")
for ko in sys.argv[2:]:
    fd, tmp = tempfile.mkstemp(); os.close(fd)
    subprocess.run([objcopy, "--dump-section", "__versions=" + tmp, ko],
                   check=False, capture_output=True)
    blob = open(tmp, "rb").read(); os.unlink(tmp)
    names = []
    for i in range(0, len(blob), 64):
        n = blob[i+8:i+64].split(b"\0",1)[0].decode("ascii","replace")
        if n: names.append(n)
    missing = [n for n in names if n not in dev]
    print(f"--- {os.path.basename(ko)}: {len(names)} imports, {len(missing)} not covered by device table")
    for n in missing[:25]:
        print(f"      {n}")
    if len(missing) > 25:
        print(f"      ... and {len(missing)-25} more")
PY
