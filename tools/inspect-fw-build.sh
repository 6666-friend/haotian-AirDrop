#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref || exit 1
echo "=== tools/build.py: fw_select build + module ids"
sed -n '70,110p' tools/build.py
echo "..."
sed -n '160,200p' tools/build.py
echo
echo "=== module/config.sh"
cat module/config.sh
echo
echo "=== controller.sh: firmware section"
sed -n '70,120p' module/controller.sh
