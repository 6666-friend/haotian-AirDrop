#!/usr/bin/env bash
STOCK=/mnt/g/airdrop/artifacts/device/stko/qca_cld3_peach_v2.ko
OURS=/home/<user>/build/ko-out/qca_cld3_peach_v2.ko
for f in "$STOCK" "$OURS"; do
	echo "=== $(basename $(dirname $f))"
	strings -a "$f" | grep -aE 'boot_wlan|boot_wlan_obj|sysfs create group failed|/dev/wlan' | head
	echo "boot_wlan count: $(strings -a "$f" | grep -ac boot_wlan)"
done
