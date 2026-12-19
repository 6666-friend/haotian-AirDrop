#!/usr/bin/env bash
# S26 Ultra AP -> super.img -> vendor.img -> /firmware listing.
#
# The AP tar stores images lz4-compressed (super.img.lz4, 13 240 321 715 bytes),
# so we take exactly that many bytes out of the tar stream and stop, instead of
# dragging the 7.9 GB userdata image along.
set -eu
F="/mnt/g/airdrop/SAMFW.COM_SM-S9480_CHC_S9480ZCS6AZK3_fac.zip"
W="$HOME/build/fw-ap"
SUPER_LZ4_SIZE=13240321715
mkdir -p "$W"
cd "$W"

hdr() { echo; echo "======== $* ========"; }

if [ ! -f super.img ]; then
	if [ ! -f super.img.lz4 ] || [ "$(stat -c %s super.img.lz4)" != "$SUPER_LZ4_SIZE" ]; then
		hdr "1) streaming super.img.lz4 out of the AP (13.2 GB, be patient)"
		rm -f super.img.lz4.part
		unzip -p "$F" "AP_*.tar.md5" 2>/dev/null \
			| tar -xO --wildcards 'super.img.lz4' 2>/dev/null \
			| head -c "$SUPER_LZ4_SIZE" > super.img.lz4.part || true
		got=$(stat -c %s super.img.lz4.part 2>/dev/null || echo 0)
		echo "got $got / $SUPER_LZ4_SIZE bytes"
		[ "$got" = "$SUPER_LZ4_SIZE" ] || { echo "short read, aborting"; exit 1; }
		mv -f super.img.lz4.part super.img.lz4
	fi
	ls -la super.img.lz4

	hdr "2) lz4 -d"
	lz4 -d -f super.img.lz4 super.img
fi

hdr "3) super.img"
ls -la super.img
file super.img

if file super.img | grep -qi sparse; then
	hdr "4) sparse -> raw"
	simg2img super.img super.raw.img && mv -f super.raw.img super.img
	ls -la super.img
fi

hdr "5) partitions in super.img"
python3 /mnt/g/airdrop/tools/lpunpack.py --list super.img

if [ ! -f vendor.img ]; then
	hdr "6) extract vendor"
	python3 /mnt/g/airdrop/tools/lpunpack.py --extract vendor super.img vendor.img
fi

hdr "7) vendor.img"
ls -la vendor.img
file vendor.img

hdr "8) /firmware in vendor"
debugfs -R "ls -l /firmware" vendor.img 2>/dev/null | head -50 || echo "(no /firmware or not ext4)"

hdr "9) WLAN-ish entries"
debugfs -R "ls -l /firmware" vendor.img 2>/dev/null | grep -iE 'amss|wlan|wcn|peach|kiwi|mbn' | head -30 || true
