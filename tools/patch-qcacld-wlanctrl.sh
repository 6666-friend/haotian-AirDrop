#!/usr/bin/env bash
# Add WLAN_CTRL_NAME=wlan to the qcacld builds: without it the driver is built
# without the /dev/wlan state-control char device (wlan_hdd_state_ctrl_param_create
# compiles to a stub), and the Wi-Fi HAL refuses to start:
#   Failed to access driver state control param ... /dev/wlan
set -eu
for f in /mnt/g/airdrop/tools/build-qcacld-show-errors.sh \
         /mnt/g/airdrop/tools/rebuild-qcacld-incremental.sh \
         /mnt/g/airdrop/tools/rebuild-qcacld-chipname.sh; do
	[ -f "$f" ] || continue
	if grep -q 'WLAN_CTRL_NAME' "$f"; then
		echo "skip (already): $f"
		continue
	fi
	sed -i 's/CHIP_NAME=peach_v2 DEVNAME=peach_v2 /CHIP_NAME=peach_v2 DEVNAME=peach_v2 WLAN_CTRL_NAME=wlan /' "$f"
	grep -n 'WLAN_CTRL_NAME' "$f" | head -2
	echo "patched: $f"
done
