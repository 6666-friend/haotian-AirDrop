#!/usr/bin/env bash
# Pull amss20.bin out of a Xiaomi modem.img and report its version/hash.
# Used to (a) validate the extraction path and (b) get the 17 Pro Max stock FW
# for comparison with the S26 Ultra donor.
set -eu
IMG=${1:?usage: fw-pull-modem.sh <modem.img> [outdir]}
OUT=${2:-$HOME/build/fw-17pm}
mkdir -p "$OUT"
cd "$OUT"

echo "=== input"
ls -la "$IMG"
file "$IMG"
head -c 4 "$IMG" | od -An -tx1

if ! file "$IMG" | grep -qi 'FAT\|MSWIN'; then
	if file "$IMG" | grep -qi sparse; then
		echo "=== sparse -> raw"
		simg2img "$IMG" modem.raw.img
		IMG="$OUT/modem.raw.img"
	fi
fi

echo
echo "=== entries of interest"
7z l "$IMG" 2>/dev/null | grep -iE 'amss|regdb|peach|bd_o[0-9]|aux_ucode' | head -20 || true

echo
echo "=== chip directories under image/"
7z l -ba "$IMG" 2>/dev/null | awk '{for(i=6;i<=NF;i++) printf "%s ", $i; print ""}' \
	| grep -o 'image/[^ /]*/' | sort -u | head -20 || true

echo
echo "=== extract all amss*/regdb*"
7z e -y -o. "$IMG" '*amss20.bin' '*amss.bin' '*regdb*.bin' '*.bin' >/dev/null 2>&1 || true
ls -la ./*.bin 2>/dev/null || echo "  nothing extracted"

echo
echo "=== version + hash"
for f in ./*.bin; do
	[ -f "$f" ] || continue
	v=$(strings -a "$f" | grep -m1 -oE 'WLAN\.(GNG|WCN)[^ ]*' || true)
	printf "%-22s %10d  %s\n" "$(basename "$f")" "$(stat -c %s "$f")" "${v:-<no version string>}"
done
sha256sum ./*.bin 2>/dev/null || true
