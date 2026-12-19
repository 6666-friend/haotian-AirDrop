#!/usr/bin/env bash
F="/mnt/g/airdrop/SAMFW.COM_SM-S9480_CHC_S9480ZCS6AZK3_fac.zip"
ls -la "$F"
echo
echo "=== zip listing"
unzip -l "$F" | head -30
