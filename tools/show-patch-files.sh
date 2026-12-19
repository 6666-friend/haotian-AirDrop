#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/kernel/patches || exit 1
echo "=== xiaomi-kernel.patch files"
grep -E '^(\+\+\+|---) ' xiaomi-kernel.patch | sort -u | head -40
echo
echo "=== dataipa.patch files"
grep -E '^\+\+\+ ' dataipa.patch | head -20
