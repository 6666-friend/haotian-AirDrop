#!/usr/bin/env bash
set -eu
M=/mnt/g/airdrop/fw-module
sed -i 's/^version=.*/version=0.6.0/; s/^versionCode=.*/versionCode=6/' "$M/module.prop"
grep -n 'version=' "$M/module.prop" | head -2
