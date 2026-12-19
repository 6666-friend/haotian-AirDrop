#!/usr/bin/env bash
# Reorganise the module firmware tree to the names the target driver actually
# requests, and add the sepolicy rule the kernel domain needs to traverse
# /data/adb.
#
#   requests seen on haotian:  peach/amss20.bin, peach/bd_o*.elf,
#                              peach/regdb_xiaomi.bin, peach/qdss_trace_config*.cfg
#   so the donor files must sit under firmware/peach/.
set -eu
M=/mnt/g/airdrop/fw-module
FW=$M/firmware

mkdir -p "$FW/peach"

for f in amss20.bin aux_ucode20.elf phy_ucode20.elf; do
	[ -f "$FW/$f" ] && mv -f "$FW/$f" "$FW/peach/$f" && echo "moved $f -> peach/"
done

echo "=== firmware tree now"
find "$FW" -type f | sort

cat > "$M/sepolicy.rule" <<'EOF'
# Kernel traverses /data/adb to the module firmware directory.
# Without this the firmware loader hits
#   avc: denied { search } for comm="kworker/u16:3" name="adb"
#   scontext=u:r:kernel:s0 tcontext=u:object_r:adb_data_file:s0 tclass=dir
# and every firmware request falls back to the stock file.
allow kernel adb_data_file dir search
EOF
echo
echo "=== sepolicy.rule"
cat "$M/sepolicy.rule"
