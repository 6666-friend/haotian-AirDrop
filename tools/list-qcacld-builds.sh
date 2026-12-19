#!/usr/bin/env bash
for f in /mnt/g/airdrop/tools/build-qcacld-show-errors.sh \
         /mnt/g/airdrop/tools/rebuild-qcacld-incremental.sh \
         /mnt/g/airdrop/tools/rebuild-qcacld-chipname.sh \
         /mnt/g/airdrop/tools/rebuild-qcacld-fixed.sh \
         /mnt/g/airdrop/tools/rebuild-qcacld-devname.sh \
         /mnt/g/airdrop/tools/build-qcacld-legacy.sh \
         /mnt/g/airdrop/tools/build-qcacld-nomodpostwarn.sh; do
	[ -f "$f" ] || continue
	echo "## $(basename "$f")"
	grep -n 'CHIP_NAME=\|WLAN_CTRL_NAME\|MODNAME=' "$f" | head -3
done
