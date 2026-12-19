#!/usr/bin/env bash
echo "=== apt candidates"
apt-cache policy android-sdk-libsparse-utils 2>/dev/null | head -5
apt-cache search lpunpack 2>/dev/null | head -5
apt-cache search liblp 2>/dev/null | head -5
echo
echo "=== ext4 tools"
for t in debugfs e2ls dumpe2fs; do command -v $t >/dev/null && echo "have $t" || echo "missing $t"; done
echo
echo "=== 7z ext support (help lists ext)"
7z i 2>/dev/null | grep -iE '^  (Ext|ext)' | head -5
echo
echo "=== python modules that could help"
python3 -c "import lz4; print('have python lz4')" 2>/dev/null || echo "no python lz4"
