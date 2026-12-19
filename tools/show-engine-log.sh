#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/xos_engine || exit 1
ls android | head; find . -name 'log.*' | head
F=$(find . -name 'log.h' | head -1)
echo "F=$F"
sed -n '1,80p' "$F"
