#!/usr/bin/env bash
set -u
P=/mnt/ero/firmware/peach
OUT=/home/<user>/build/fw-ap/s26u-fw
mkdir -p "$OUT"

echo "=== /firmware/peach"
ls -la "$P" | head -40

echo
echo "=== amss entries"
ls -la "$P" | grep -i amss

echo
echo "=== pull amss20.bin"
if [ -f "$P/amss20.bin" ]; then
	cp -f "$P/amss20.bin" "$OUT/amss20.bin"
else
	ls "$P" | grep -i 'amss' | head
fi

if [ -f "$OUT/amss20.bin" ]; then
	ls -la "$OUT/amss20.bin"
	sha256sum "$OUT/amss20.bin"
	echo "--- version"
	strings -a "$OUT/amss20.bin" | grep -m3 -E 'WLAN\.|GNG'
	echo "--- feature keywords"
	for k in passthru passthrough wonder wondertap AWDL awdl; do
		printf "  %-12s %s\n" "$k" "$(strings -a "$OUT/amss20.bin" | grep -ci "$k")"
	done
fi

echo
echo "=== /etc/wifi/peach_v2"
ls -la /mnt/ero/etc/wifi/peach_v2 2>/dev/null | head -10
