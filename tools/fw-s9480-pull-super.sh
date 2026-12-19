#!/usr/bin/env bash
# Stream super.img straight out of the AP inside the 20 GB ODIN zip.
# One pass over the archive, no 22 GB intermediate tar on disk.
set -eu
F="/mnt/g/airdrop/SAMFW.COM_SM-S9480_CHC_S9480ZCS6AZK3_fac.zip"
W="$HOME/build/fw-ap"
mkdir -p "$W"
cd "$W"

echo "=== free space"
df -h "$W" | tail -1

if [ -f super.img ]; then
	echo "super.img already present: $(ls -la super.img)"
	exit 0
fi

echo "=== streaming AP -> super.img (this reads the whole AP, be patient)"
unzip -p "$F" "AP_*.tar.md5" \
	| tar -xO --wildcards 'super.img' '*/super.img' > super.img.part 2>/dev/null || true

sz=$(stat -c %s super.img.part 2>/dev/null || echo 0)
echo "streamed: $sz bytes"
if [ "$sz" -lt 1000000 ]; then
	echo "no super.img matched; falling back to listing member names"
	unzip -p "$F" "AP_*.tar.md5" | tar -tf - | grep -E '\.img$' | head -20 > ap-members.txt
	cat ap-members.txt
	rm -f super.img.part
	exit 1
fi
mv -f super.img.part super.img
ls -la super.img
file super.img
