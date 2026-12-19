#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref/kernel/patches || exit 1
diff -u wlan.patch /mnt/g/airdrop/artifacts/wlan-new.patch > /tmp/wlan-diff.txt || true
wc -l /tmp/wlan-diff.txt
grep -n '^@@\|^diff --git' /tmp/wlan-diff.txt | head -60
