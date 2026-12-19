#!/usr/bin/env bash
set -eu
M=/mnt/g/airdrop/fw-module
cp -f /home/<user>/build/ko-out/wonder.ko "$M/kmod/wonder.ko"
cp -f /home/<user>/build/ko-out/qca_cld3_peach_v2.ko "$M/kmod/qca_cld3_peach_v2.ko"
sed -i 's/^version=.*/version=0.13.0/; s/^versionCode=.*/versionCode=13/' "$M/module.prop"
grep -n '^version' "$M/module.prop" | head -2
ls -la "$M/kmod"
