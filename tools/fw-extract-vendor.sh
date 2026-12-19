#!/usr/bin/env bash
# From a Samsung AP package (or a bare super.img / vendor.img) to the WLAN
# firmware blob, without mounting anything and without root.
#
#   tools/fw-extract-vendor.sh <AP_*.tar.md5 | super.img | vendor.img> [workdir]
#
# Result: $WORK/vendor.img and a listing of /firmware plus every amss*/wlan*
# candidate copied to $WORK/fw-candidates/.
set -eu

IN=${1:?usage: fw-extract-vendor.sh <AP tar | super.img | vendor.img> [workdir]}
WORK=${2:-$HOME/build/fw-ap}
TOOLS=/mnt/g/airdrop/tools
mkdir -p "$WORK/fw-candidates"
cd "$WORK"

echo "=== 0) identify input"
file "$IN"

# 1) tar -> super.img / vendor.img
if [ ! -f super.img ] && [ ! -f vendor.img ]; then
	case "$IN" in
	*.tar.md5|*.tar)
		echo "=== 1) listing the AP tar (img entries only)"
		tar -tf "$IN" | grep -E '\.img$' | head -20
		echo "=== extracting super.img / vendor.img"
		tar -xf "$IN" --wildcards '*super.img' 2>/dev/null || true
		[ -f super.img ] || tar -xf "$IN" --wildcards '*vendor.img' 2>/dev/null || true
		# Samsung sometimes nests them under a directory
		[ -f super.img ] || super=$(tar -tf "$IN" | grep -E 'super\.img$' | head -1)
		[ -f super.img ] || { [ -n "${super:-}" ] && tar -xf "$IN" "$super" && mv -f "$super" super.img; }
		;;
	*)
		cp -f "$IN" .
		base=$(basename "$IN")
		[ "$base" = super.img ] || [ "$base" = vendor.img ] || mv -f "$base" "$(echo "$base" | grep -q super && echo super.img || echo vendor.img)"
		;;
	esac
fi
ls -la ./*.img 2>/dev/null || { echo "no .img produced; check the archive"; exit 1; }

# 2) sparse -> raw, then split super.img into partitions
if [ -f super.img ]; then
	echo "=== 2) super.img: sparse?"
	if file super.img | grep -qi sparse; then
		simg2img super.img super.raw.img && mv -f super.raw.img super.img
		echo "converted sparse -> raw"
	fi
	echo "=== partitions in super.img"
	python3 "$TOOLS/lpunpack.py" --list super.img
	if [ ! -f vendor.img ]; then
		echo "=== extracting vendor"
		python3 "$TOOLS/lpunpack.py" --extract vendor super.img vendor.img
	fi
fi

# 3) vendor.img is ext4: list and pull firmware files with debugfs (no mount)
echo "=== 3) vendor.img: ext4?"
file vendor.img
echo
echo "=== /firmware listing"
debugfs -R "ls -l /firmware" vendor.img 2>/dev/null | head -60 || true
echo
echo "=== candidates (amss / wlan / mbn / elf)"
debugfs -R "ls -l /firmware" vendor.img 2>/dev/null \
	| grep -iE 'amss|wlan|wcn|mbn|elf|bd_|regdb' | head -40 || true

echo
echo "=== 4) dump every candidate with debugfs"
for f in $(debugfs -R "ls /firmware" vendor.img 2>/dev/null | tr -s ' ' '\n' | grep -viE '^\.{1,2}$'); do
	case "$f" in
	*amss*|*wlan*|*WLAN*|*mbn|*bd_o*|*regdb*|*aux_ucode*)
		debugfs -R "dump -p /firmware/$f $WORK/fw-candidates/$f" vendor.img 2>/dev/null \
			&& echo "  pulled $f" ;;
	esac
done
ls -la fw-candidates/

echo
echo "=== 5) WLAN version strings found"
for f in fw-candidates/*; do
	[ -f "$f" ] || continue
	v=$(strings -a "$f" 2>/dev/null | grep -m1 -oE 'WLAN\.GNG[^ ]*')
	[ -n "$v" ] && echo "  $(basename "$f"): $v" && sha256sum "$f"
done
