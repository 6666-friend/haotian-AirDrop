#!/usr/bin/env bash
D=/mnt/g/airdrop/artifacts/device/stko
echo "=== firmware file names requested by the stock modules"
for m in cnss2.ko qca_cld3_peach_v2.ko; do
	echo "-- $m"
	strings -a "$D/$m" | grep -aE '\.mbn|\.bin$|\.elf|amss|wlanmdsp|bdwlan|qca_cld/' \
		| grep -avE '^\.|/lib/|\.c$' | sort -u | head -25
	echo
done
