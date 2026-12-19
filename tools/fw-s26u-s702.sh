#!/usr/bin/env bash
set -eu
W="$HOME/build/fw-s26u"
cd "$W"
echo "=== extract the odd ones"
7z e -y -o out 'modem.bin' 'image/S702/*' 'image/kaanapali/*' 'verinfo/*' 'image/S702/ver_info.txt' >/dev/null 2>&1 || true
ls -la out/ 2>/dev/null || true

echo
echo "=== ver_info files"
for f in out/ver_info.txt out/ver_info.txt; do [ -f "$f" ] && { echo "-- $f"; head -20 "$f"; }; done

echo
echo "=== s702_firmware.bin"
if [ -f out/s702_firmware.bin ]; then
	ls -la out/s702_firmware.bin
	file out/s702_firmware.bin
	echo "--- strings (wlan/qca/amss-ish)"
	strings -a out/s702_firmware.bin | grep -aiE 'WLAN\.GNG|qca|amss|peach|wcn|wonder|passthru' | head -15
	echo "--- first 32 bytes"
	head -c 32 out/s702_firmware.bin | od -An -tx1
fi
