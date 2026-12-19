#!/bin/bash
# Compare the cfg80211 NAN registration check between the device's stock
# cfg80211.ko and the locally built 6.6.57 one.
DEV=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
LOC=/home/<user>/build/out-gki/net/wireless/cfg80211.ko

for f in "$DEV" "$LOC"; do
    echo "=============== $f"
    readelf -sW "$f" | grep -w wiphy_register
done
