#!/usr/bin/env bash
set -u
echo "=== latest release info"
curl -sL "https://api.github.com/repos/wxxsfxyzm/MiAirDrop/releases/latest" \
	| python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tag_name'), d.get('name')); [print(' ', a['name'], a['size'], a['browser_download_url']) for a in d.get('assets',[])]" 2>&1 | head -20
