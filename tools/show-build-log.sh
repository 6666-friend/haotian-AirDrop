#!/usr/bin/env bash
set -u
L="$HOME/build/logs/nan-off-build.log"
echo "lines: $(wc -l < "$L")"
echo "--- head ---"
head -20 "$L"
echo "--- tail ---"
tail -12 "$L"
