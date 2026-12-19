#!/usr/bin/env bash
for p in /mnt/ero/firmware /mnt/ero/firmware-modem /mnt/ero/firmware_mnt; do
	echo "== $p"
	ls "$p" 2>/dev/null | grep -iE 'amss|wlan|wcn|peach|kiwi|qca|bdwlan' | head -30
done
echo
echo "== any directory named peach/kiwi anywhere under /mnt/ero (depth 3)"
find /mnt/ero -maxdepth 3 -iname '*peach*' -o -maxdepth 3 -iname '*kiwi*' 2>/dev/null | head -20
