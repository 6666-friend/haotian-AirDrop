#!/usr/bin/env bash
set -eu
W="$HOME/build/fw-s26u"
cd "$W"

echo "=== tools"
for t in lz4 unlz4; do command -v "$t" >/dev/null && echo "have $t" || echo "missing $t"; done

if [ ! -f modem.bin ]; then
	echo "=== extract modem.bin.lz4 from tar"
	tar -xf CP.tar.md5 modem.bin.lz4
	ls -la modem.bin.lz4
	echo "=== decompress"
	if command -v lz4 >/dev/null; then
		lz4 -d -f modem.bin.lz4 modem.bin
	else
		7z x -y -so modem.bin.lz4 > modem.bin
	fi
fi
ls -la modem.bin
echo
echo "=== file type"
file modem.bin
echo
echo "=== sparse?"
head -c 4 modem.bin | od -An -tx1
