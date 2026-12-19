#!/usr/bin/env bash
W="$HOME/build/miairdrop-rel"
mkdir -p "$W"
cd "$W"
Z=MiAirDrop-2026.12.13.1.zip
echo "=== attempt download with status"
curl -L --retry 2 --connect-timeout 20 -o "$Z" -w "http=%{http_code} size=%{size_download} err=%{errormsg}\n" \
	"https://github.com/wxxsfxyzm/MiAirDrop/releases/download/2026.12.13.1/$Z" 2>&1 | tail -5
ls -la "$Z" 2>/dev/null
file "$Z" 2>/dev/null | head -1
