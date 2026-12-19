#!/usr/bin/env bash
set -eu
M=/mnt/g/airdrop/fw-module
cp -f /home/<user>/build/ko-out/qca_cld3_peach_v2.ko "$M/kmod/qca_cld3_peach_v2.ko"
cp -f /home/<user>/build/ko-out/wonder.ko "$M/kmod/wonder.ko"
sed -i 's/^version=.*/version=0.17.0/; s/^versionCode=.*/versionCode=17/' "$M/module.prop"
grep -n '^version' "$M/module.prop" | head -2
echo "=== debug strings left in the ko (expect none of ours)"
strings -a "$M/kmod/qca_cld3_peach_v2.ko" | grep -aE 'Wonder TX comp|wt peer caps|ADD_STA_RSP status ok|raw RX hdr|raw TX hdr|wt-init FAIL|small frame beyond' | head
strings -a "$M/kmod/wonder.ko" | grep -a 'bw_override' | head
