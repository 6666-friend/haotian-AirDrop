#!/usr/bin/env bash
W="$HOME/build/fw-s26u"
cd "$W"
echo "=== full file list (names only, dirs with /)"
7z l -ba modem.bin 2>/dev/null | awk '{$1=$2=$3=$4=$5=""; sub(/^ +/,""); print}' | grep -v '/$' | head -120
