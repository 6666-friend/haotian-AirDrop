#!/usr/bin/env bash
set -u
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
DEV=/mnt/g/airdrop/artifacts/device/stko
OUT="$HOME/build/stock-abi"
export READELF="$CL/llvm-readelf"
export OBJCOPY="$CL/llvm-objcopy"

echo "=== sanity: extract one known symbol and cross-check ==="
python3 /mnt/g/airdrop/m1-stub/extract-export-crc.py "$DEV/mac80211.ko" \
  -o "$OUT/mac80211-exports.symvers" --module-name mac80211 2>&1 | tail -3
grep -P '\tieee80211_register_hw\t' "$OUT/mac80211-exports.symvers" || echo "(probe missing)"

echo
echo "=== sample lines ==="
head -3 "$OUT/mac80211-exports.symvers"

echo
echo "=== self-check: parse a module WE built and compare against its own Module.symvers ==="
OWN="$HOME/build/out-gki/net/mac80211/mac80211.ko"
if [ -f "$OWN" ]; then
  python3 /mnt/g/airdrop/m1-stub/extract-export-crc.py "$OWN" \
    -o "$OUT/selfcheck.symvers" --module-name mac80211 2>&1 | tail -2
  echo "--- compare 5 symbols between extracted and kbuild-generated table:"
  for s in ieee80211_register_hw ieee80211_tx_dequeue wiphy_to_ieee80211_hw; do
    a=$(grep -P "\t${s}\t" "$OUT/selfcheck.symvers" | awk '{print $1}')
    b=$(grep -P "\t${s}\t" "$HOME/build/out-gki/Module.symvers" | awk '{print $1}')
    printf '%-30s extracted=%s kbuild=%s %s\n' "$s" "${a:-none}" "${b:-none}" "$([ "$a" = "$b" ] && echo MATCH || echo DIFF)"
  done
fi
