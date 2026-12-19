#!/bin/bash
# Disassemble the instruction window around wiphy_register+0x198 for both the
# device stock cfg80211.ko and our locally built one, so the exact predicate
# that fails can be identified.
DEV=/mnt/g/airdrop/artifacts/device/stko/cfg80211.ko
LOC=/home/<user>/build/out-gki/net/wireless/cfg80211.ko

echo "############ DEVICE cfg80211.ko : wiphy_register+0x150 .. +0x1c0"
llvm-objdump -d --no-show-raw-insn --start-address=0x17f8 --stop-address=0x1868 "$DEV"
echo
echo "############ LOCAL cfg80211.ko : wiphy_register+0x150 .. +0x1c0"
llvm-objdump -d --no-show-raw-insn --start-address=0x1988 --stop-address=0x19f8 "$LOC"
