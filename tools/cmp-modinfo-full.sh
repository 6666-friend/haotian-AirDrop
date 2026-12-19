#!/usr/bin/env bash
STOCK=/mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko
OURS=/home/<user>/build/ko-out/qca_cld3_peach_v2.ko
for f in "$STOCK" "$OURS"; do
	echo "=== $(basename $(dirname $f))"
	readelf -p .modinfo "$f" 2>/dev/null | grep -a 'parm=' | sed 's/.*parm=//' | sort | tr '\n' ' '
	echo
	echo "--- strings matching con_mode/fwpath/state"
	strings -a "$f" | grep -aiE 'con_mode|fwpath|driver_state|state_control|parameters/' | head -10
done
