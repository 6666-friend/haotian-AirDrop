#!/usr/bin/env bash
set -u
W="$HOME/build/miairdrop-ref/kernel/wonder"
Q="$HOME/build/wlan-popsicle/qcacld-3.0"

echo "=== wonder Makefile ==="
cat "$W/Makefile"
echo
echo "=== wonder Kconfig ==="
cat "$W/Kconfig"
echo
echo "=== qcacld Module.symvers: does it export the wondertap ops? ==="
if [ -f "$Q/Module.symvers" ]; then
  wc -l < "$Q/Module.symvers"
  grep -n 'wondertap\|wonder' "$Q/Module.symvers" | head -10
else
  echo "(no Module.symvers in qcacld dir)"
fi
echo
echo "=== does the built .ko export it? ==="
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
"$CL/llvm-nm" --defined-only "$HOME/build/ko-out/qca_cld3_peach_v2.ko" 2>/dev/null | grep -i wondertap | head -10
echo "--- kstrtab entries:"
"$CL/llvm-readelf" -S "$HOME/build/ko-out/qca_cld3_peach_v2.ko" 2>/dev/null | grep -c 'ksymtab' || true
strings "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -c '^wlan_drv_wondertap_ops$' || true
