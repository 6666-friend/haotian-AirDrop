#!/usr/bin/env bash
W="$HOME/build/fw-s26u"
cd "$W"
mkdir -p out
echo "=== tools"; command -v mcopy >/dev/null && echo have mcopy || echo missing mcopy

for f in "image/S702/s702_firmware.bin" "image/S702/ver_info.txt" "verinfo/ver_info.txt"; do
	base=$(basename "$f")
	echo "--- $f"
	if command -v mcopy >/dev/null; then
		mcopy -o -i modem.bin "::/$f" "out/$base" 2>&1 | head -2
	fi
	[ -f "out/$base" ] || 7z e -y -oout modem.bin "$f" 2>&1 | tail -2
	ls -la "out/$base" 2>/dev/null || echo "   (not extracted)"
done

echo
echo "=== ver_info.txt"
[ -f out/ver_info.txt ] && head -25 out/ver_info.txt

echo
echo "=== s702_firmware.bin"
if [ -f out/s702_firmware.bin ]; then
	file out/s702_firmware.bin
	head -c 32 out/s702_firmware.bin | od -An -tx1
	echo "--- strings"
	strings -a out/s702_firmware.bin | grep -aiE 'WLAN|qca|amss|peach|wcn|wonder|passthru' | head -12
fi
