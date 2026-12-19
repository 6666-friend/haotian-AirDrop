#!/usr/bin/env bash
STOCK=/mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko
OURS=/home/<user>/build/ko-out/qca_cld3_peach_v2.ko
for f in "$STOCK" "$OURS"; do
	echo "=== $(basename $(dirname $f))/$(basename $f)"
	modinfo -p "$f" 2>/dev/null | cut -d: -f1 | sort > /tmp/p_$(basename $(dirname $f)).txt
	cat /tmp/p_$(basename $(dirname $f)).txt | tr '\n' ' '; echo
done
echo
echo "=== diff (stock vs ours)"
diff /tmp/p_stko.txt /tmp/p_ko-out.txt || true
