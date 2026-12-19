#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
F=$(grep -rl 'typedef struct' --include=*.h qcacld-3.0/core/mac/inc 2>/dev/null | head -1)
grep -rn 'ucastCipher' --include=*.h qcacld-3.0 | head -5
echo "=== AddStaParams struct fields"
grep -rn 'tpAddStaParams' --include=*.h qcacld-3.0 | head -5
