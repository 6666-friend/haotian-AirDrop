#!/usr/bin/env bash
# Copy the S26U peach firmware files into the KernelSU firmware module and
# rebuild the flashable zip.
set -eu
SRC=/mnt/ero/firmware/peach
MOD=/mnt/g/airdrop/fw-module/firmware

echo "=== copy"
for f in amss20.bin aux_ucode20.elf phy_ucode20.elf regdb.bin qdss_trace_config_v2.cfg; do
	[ -f "$SRC/$f" ] && cp -f "$SRC/$f" "$MOD/$f" && echo "  $f"
done
# board data variants
for f in "$SRC"/bdwlan.elf*; do
	[ -f "$f" ] && cp -f "$f" "$MOD/$(basename "$f")"
done
ls -la "$MOD"

echo
echo "=== rebuild module zip"
python3 /mnt/g/airdrop/tools/build-fw-module.py

echo
echo "=== zip content check"
python3 - <<'PY'
import zipfile
z = zipfile.ZipFile("/mnt/g/airdrop/artifacts/fw-module/haotian_peach_fw-0.1.0.zip")
tot = 0
for i in z.infolist():
    print("  %-34s %9d" % (i.filename, i.file_size))
    tot += i.file_size
print("total %d bytes" % tot)
PY
