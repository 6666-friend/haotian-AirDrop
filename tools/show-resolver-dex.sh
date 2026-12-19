#!/usr/bin/env bash
D=/home/<user>/build/miresolver
mkdir -p "$D" && cd "$D" || exit 1
unzip -o -q /mnt/g/airdrop/artifacts/device/MiIntentResolver.apk 'classes*.dex' 'AndroidManifest.xml' 2>/dev/null
ls -la classes*.dex 2>/dev/null
echo "=== files containing the class name"
for f in classes*.dex; do
  n=$(strings -a "$f" | grep -c 'ChooserActivityStubImpl')
  m=$(strings -a "$f" | grep -c 'checkStartGalleryActivity')
  echo "$f: StubImpl=$n checkStart=$m"
done
echo "=== class/method names of interest"
strings -a classes*.dex 2>/dev/null | grep -aE 'ChooserActivityStubImpl|checkStartGalleryActivity|GallerySystemShareDialog|ChooserActivity' | sort -u | head -30
