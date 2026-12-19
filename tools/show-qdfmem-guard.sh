#!/usr/bin/env bash
set -u
F="$HOME/build/wlan-popsicle/qcacld-3.0/cmn/qdf/inc/qdf_mem.h"
echo "=== guard context around the declaration ==="
sed -n '1500,1560p' "$F" | cut -c1-160
