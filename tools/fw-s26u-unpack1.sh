#!/usr/bin/env bash
WINHOME="${WINHOME:-/mnt/c/Users/${WINUSER:-$USER}}"
set -eu
F="$WINHOME/Downloads/CP_S9480ZCS6AZK1_CP37245363_MQB117346172_REV00_user_low_ship_MULTI_CERT.tar.md5.zip"
W="$HOME/build/fw-s26u"
mkdir -p "$W"
cd "$W"

if [ ! -f CP.tar.md5 ]; then
	echo "=== unzip outer"
	unzip -o -q "$F" -d "$W"
	mv -f "$W"/CP_S9480*.tar.md5 "$W/CP.tar.md5"
fi
ls -la CP.tar.md5

echo
echo "=== tar contents"
tar -tf CP.tar.md5 | head -40
echo
echo "=== entries matching modem/wlan/amss"
tar -tf CP.tar.md5 | grep -iE 'modem|wlan|amss|nlh|nand' | head -20
