#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEST="$HOME/build/offsets-mod"
export PATH="$CL:$PATH"
export LOCALVERSION=

mkdir -p "$DEST"
cp /mnt/g/airdrop/probe-mod/offsets.c "$DEST/"
printf 'obj-m += offsets.o\n' > "$DEST/Makefile"
printf 'obj-m += offsets.o\n' > "$DEST/Kbuild"

make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 M="$DEST" \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" modules 2>&1 | tail -4

KO="$DEST/offsets.ko"
echo
echo "=== offsets in OUR build (symbol size = value) ==="
"$CL/llvm-nm" -S --size-sort "$KO" 2>/dev/null | grep -E ' off_| size_wiphy' | awk '{printf "  %-24s 0x%x (%d)\n", $4, strtonum("0x"$2), strtonum("0x"$2)}'
echo
echo "=== device cfg80211 expects (from disassembly) ==="
echo "  interface_modes     0x60   (u16 load at wiphy+0x60)"
echo "  nan_supported_bands 0x590  (u8 load at wiphy+0x590)"
