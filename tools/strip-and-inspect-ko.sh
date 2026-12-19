#!/usr/bin/env bash
set -u
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
KO="$Q/qca_cld3_peach_v2.ko"
OUTDIR="$HOME/build/ko-out"
mkdir -p "$OUTDIR"

[ -f "$KO" ] || { echo "no .ko"; exit 1; }

echo "=== strip debug info ==="
cp "$KO" "$OUTDIR/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$OUTDIR/qca_cld3_peach_v2.ko.debug" \
  -o "$OUTDIR/qca_cld3_peach_v2.ko" 2>&1 | head -3
ls -la "$OUTDIR"/*.ko | awk '{printf "%-60s %8.1f MB\n", $9, $5/1048576}'

echo
echo "=== vermagic of stripped ==="
modinfo "$OUTDIR/qca_cld3_peach_v2.ko" 2>/dev/null | grep -E 'vermagic|^name|^depends'

echo
echo "=== key vendor symbols in the undefined set ==="
nm -u "$OUTDIR/qca_cld3_peach_v2.ko" 2>/dev/null | awk '{print $NF}' | sort -u > /tmp/undef.txt
wc -l < /tmp/undef.txt | xargs echo "total undefined:"
for s in get_hw_country_version cfg80211_register_netdevice cnss_register_driver wlan_drv_wondertap_ops ipa3_ctx; do
  if grep -qx "$s" /tmp/undef.txt; then echo "  NEEDS  $s"; else echo "  has-internal/absent  $s"; fi
done

echo
echo "=== grouped undefined prefixes ==="
awk -F_ '{print $1}' /tmp/undef.txt | sort | uniq -c | sort -rn | head -12
