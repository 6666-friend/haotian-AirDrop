#!/usr/bin/env bash
F="/mnt/g/airdrop/SAMFW.COM_SM-S9480_CHC_S9480ZCS6AZK3_fac.zip"
W="$HOME/build/fw-ap"
echo "=== workdir"
ls -la "$W" 2>/dev/null || echo "(missing)"
echo
echo "=== ap-members.txt from the failed run"
head -25 "$W/ap-members.txt" 2>/dev/null || echo "(empty/missing)"
echo
echo "=== cheap early-exit listing of the AP tar (stops at the first matches)"
unzip -p "$F" "AP_*.tar.md5" 2>/dev/null \
	| tar -tvf - 2>/dev/null \
	| grep -m12 -iE 'super|vendor\.img|\.img\.lz4' \
	| awk '{print $3, $6, $NF}'
echo "(pipe closed early on purpose)"
