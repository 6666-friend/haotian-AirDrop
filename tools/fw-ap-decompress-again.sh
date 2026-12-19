#!/usr/bin/env bash
# The first lz4 -d was truncated when the host disk filled up: the sparse
# super.img has to be exactly 14 418 684 704 bytes.  Re-do it (we still have
# super.img.lz4) and then list the partitions.
set -eu
W="$HOME/build/fw-ap"
cd "$W"

WANT=14418684704
cur=$(stat -c %s super.img 2>/dev/null || echo 0)
echo "current super.img: $cur / $WANT"

if [ "$cur" != "$WANT" ]; then
	rm -f super.img
	echo "=== lz4 -d super.img.lz4"
	lz4 -d -f super.img.lz4 super.img 2>/dev/null
	cur=$(stat -c %s super.img)
	echo "now: $cur / $WANT"
	[ "$cur" = "$WANT" ] || { echo "STILL SHORT — host disk full?"; df -h . | tail -1; exit 1; }
fi

echo
echo "=== partitions"
python3 /mnt/g/airdrop/tools/lpunpack.py --list super.img
