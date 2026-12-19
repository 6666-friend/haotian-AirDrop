#!/usr/bin/env bash
WINHOME="${WINHOME:-/mnt/c/Users/${WINUSER:-$USER}}"
F="$WINHOME/Downloads/CP_S9480ZCS6AZK1_CP37245363_MQB117346172_REV00_user_low_ship_MULTI_CERT.tar.md5.zip"
ls -la "$F"
echo
file "$F"
echo
echo "=== outer zip listing (first 20)"
unzip -l "$F" | head -20
echo
echo "=== tools"
for t in unzip tar 7z simg2img lpunpack; do
	command -v "$t" >/dev/null && echo "have $t: $(command -v $t)" || echo "missing $t"
done
