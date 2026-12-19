#!/usr/bin/env bash
# Replace our S26U (China build 151061) amss20.bin with MiAirDrop's blob (149478),
# which advertises the Xiaomi Wonder passthrough services.
set -eu
M=/mnt/g/airdrop/fw-module
cp -f /tmp/mad2/firmware/peach/amss20.bin "$M/firmware/peach/amss20.bin"
cp -f /tmp/mad2/firmware/peach/regdb_xiaomi.bin "$M/firmware/peach/regdb_xiaomi.bin"
sed -i 's/^version=.*/version=0.7.0/; s/^versionCode=.*/versionCode=7/' "$M/module.prop"
sha256sum "$M/firmware/peach/amss20.bin" "$M/firmware/peach/regdb_xiaomi.bin"
ls -la "$M/firmware/peach/"
