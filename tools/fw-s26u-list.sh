#!/usr/bin/env bash
set -eu
W="$HOME/build/fw-s26u"
cd "$W"

echo "=== modems top-level dirs"
7z l modem.bin 2>/dev/null | awk '{print $NF}' | grep -E '^image/' | cut -d/ -f1-2 | sort -u | head -20

echo
echo "=== anything named amss / regdb / peach / bd_"
7z l modem.bin 2>/dev/null | grep -iE 'amss|regdb|peach|bd_o[0-9]|aux_ucode' | head -30

echo
echo "=== total entries"
7z l modem.bin 2>/dev/null | tail -3
