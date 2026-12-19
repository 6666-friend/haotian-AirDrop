#!/usr/bin/env bash
F=/home/<user>/build/wonder-6.6/wondertap.c
N=$(grep -n 'int wondertap_set_freq' "$F" | head -1 | cut -d: -f1)
echo "N=$N"
sed -n "${N},$((N+50))p" "$F"
