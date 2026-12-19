#!/usr/bin/env bash
D=/home/<user>/build/migallery
mkdir -p "$D" && cd "$D" || exit 1
unzip -o -q /mnt/g/airdrop/artifacts/device/MiGallery.apk 'classes*.dex' 2>/dev/null
ls -la classes*.dex | head
for s in 'INTERACT.ACTIVITY' 'START_TAP_SHARE_SERVICE' 'EXTRA_TARGET_TYPE' 'EXTRA_TARGET_PACKAGE' 'EXTRA_SHARE_FILES' 'TransActivity'; do
  n=$(strings -a classes*.dex 2>/dev/null | grep -c -- "$s")
  echo "$s: $n"
done
