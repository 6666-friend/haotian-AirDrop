#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
SRC=/mnt/g/airdrop/probe-mod
DEST="$HOME/build/probe-mod"
export PATH="$CL:$PATH"
export LOCALVERSION=

mkdir -p "$DEST"
cp "$SRC/airdrop_probe.c" "$DEST/"
cat > "$DEST/Makefile" <<'EOF'
obj-m += airdrop_probe.o
EOF
cat > "$DEST/Kbuild" <<'EOF'
obj-m += airdrop_probe.o
EOF

make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$DEST" modules 2>&1 | tail -8

KO="$DEST/airdrop_probe.ko"
ls -la "$KO" 2>/dev/null || { echo MISSING; exit 1; }
"$CL/llvm-strip" --strip-debug "$KO" -o "$DEST/airdrop_probe_stripped.ko"
cp "$DEST/airdrop_probe_stripped.ko" /mnt/g/airdrop/artifacts/build-6118/airdrop_probe.ko
echo
modinfo "$DEST/airdrop_probe_stripped.ko" | grep -E 'vermagic|^name|^depends'
ls -la /mnt/g/airdrop/artifacts/build-6118/airdrop_probe.ko
