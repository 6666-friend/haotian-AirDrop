#!/usr/bin/env bash
set -u
G="$HOME/build/gki-6.6.57"
OUT="$HOME/build/out-gki"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
W="$HOME/build/wonder-6.6"
SYM="$HOME/build/stock-abi/final.symvers"
QC_SYM="$HOME/build/wlan-popsicle/qcacld-3.0/Module.symvers"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== build wonder.ko ==="
# wonder imports wondertap_provider_get from qca_cld3 (direct binding); that is
# the only place its CRC exists, so qca_cld3 must already be built.
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$W" \
  CONFIG_ANDROID_WONDER=m \
  KBUILD_EXTRA_SYMBOLS="$QC_SYM" \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules 2>&1 | tail -40

echo
echo "=== artefact ==="
KO="$W/wonder.ko"
if [ -f "$KO" ]; then
  cp "$KO" "$HOME/build/ko-out/wonder.ko.debug"
  "$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/wonder.ko.debug" -o "$HOME/build/ko-out/wonder.ko"
  # keep the Windows-side artefact in sync (it used to go stale silently)
  cp "$HOME/build/ko-out/wonder.ko" /mnt/g/airdrop/artifacts/build/wonder.ko
  ls -la "$HOME/build/ko-out/"*.ko | awk '{printf "%-52s %7.1f MB\n", $9, $5/1048576}'
  modinfo "$HOME/build/ko-out/wonder.ko" | grep -E 'vermagic|^name|^depends|^license'
else
  echo "NO wonder.ko"
fi
