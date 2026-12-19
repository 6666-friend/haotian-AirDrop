#!/usr/bin/env bash
GW=$(ip route | awk '/^default/ {print $3; exit}')
echo "gateway: $GW"
for P in "http://127.0.0.1:7897" "http://$GW:7897"; do
	echo "=== proxy $P"
	curl -sS -m 15 -x "$P" -o /dev/null -w "http=%{http_code}\n" \
		"https://github.com/wxxsfxyzm/MiAirDrop/releases/download/2026.12.13.1/MiAirDrop-2026.12.13.1.zip" 2>&1 | tail -2
done
