#!/usr/bin/env bash
F=/home/<user>/build/wonder-6.6/mac80211.c
sed -n '746,800p' "$F"
echo "=== add_interface"
N=$(grep -n 'static int wonder_add_interface' "$F" | head -1 | cut -d: -f1)
echo "N=$N"
sed -n "${N},$((N+80))p" "$F"
