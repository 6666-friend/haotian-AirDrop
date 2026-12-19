#!/usr/bin/env bash
cd /home/<user>/build || exit 1
bash /mnt/g/airdrop/tools/rebuild-qcacld-incremental.sh > /tmp/bld.log 2>&1
grep -n -i -B3 -A8 'error' /tmp/bld.log | head -60
