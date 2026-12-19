#!/usr/bin/env bash
set -eu
W="$HOME/build/miairdrop-rel"
mkdir -p "$W"
cd "$W"
Z=MiAirDrop-2026.12.13.1.zip
if [ ! -f "$Z" ]; then
	echo "=== downloading"
	curl -sL -o "$Z" "https://github.com/wxxsfxyzm/MiAirDrop/releases/download/2026.12.13.1/$Z"
	ls -la "$Z"
fi
echo "=== contents"
unzip -l "$Z" | head -40
