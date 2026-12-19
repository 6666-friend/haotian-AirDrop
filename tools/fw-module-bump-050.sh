#!/usr/bin/env bash
set -eu
M=/mnt/g/airdrop/fw-module
cp -f /home/<user>/build/ko-out/qca_cld3_peach_v2.ko "$M/kmod/qca_cld3_peach_v2.ko"
ls -la "$M/kmod"
sed -i 's/^version=.*/version=0.5.0/; s/^versionCode=.*/versionCode=5/' "$M/module.prop"
cat "$M/module.prop"
