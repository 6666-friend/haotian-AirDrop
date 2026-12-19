#!/usr/bin/env bash
unzip -l /mnt/g/airdrop/artifacts/device/MiGallery.apk | awk '{print $4}' | awk -F/ '{print $1}' | sort | uniq -c | head -20
echo "=== .dex or classes entries"
unzip -l /mnt/g/airdrop/artifacts/device/MiGallery.apk | grep -aE 'dex|classes' | head -10
