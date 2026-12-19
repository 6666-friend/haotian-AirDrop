#!/usr/bin/env bash
set -eu
G="$HOME/build/gki-6.6.118"
OUT="$HOME/build/out-6118"
W="$HOME/build/wlan-popsicle"
Q="$W/qcacld-3.0"
WD="$HOME/build/wonder-6.6"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
ABI="$HOME/build/stock-abi"
export PATH="$CL:$PATH"
export LOCALVERSION=

echo "=== 1. merge CRC tables into the 6.6.118 primary table ==="
python3 - "$OUT/vmlinux.symvers" "$ABI/combined-all.symvers" "$ABI/device-exports.symvers" "$OUT/Module.symvers" <<'PY'
import sys

def load(path):
    d = {}
    try:
        fh = open(path, errors="replace")
    except FileNotFoundError:
        return d
    for line in fh:
        f = line.rstrip("\n").split("\t")
        if len(f) < 4:
            continue
        try:
            crc = int(f[0], 16)
        except ValueError:
            continue
        d[f[1]] = (crc, f[2], f[3])
    return d

vml  = load(sys.argv[1])   # 6.6.118 vmlinux, device config
vers = load(sys.argv[2])   # device module __versions (imports)
expo = load(sys.argv[3])   # device module exports (__kcrctab)

merged = dict(vml)
merged.update(vers)
merged.update(expo)

lines = [f"0x{c:08x}\t{s}\t{m}\t{e}\t" for s, (c, m, e) in sorted(merged.items())]
open(sys.argv[4], "w").write("\n".join(lines) + "\n")
print(f"vmlinux(6.6.118)={len(vml)}  device __versions={len(vers)}  device exports={len(expo)}  merged={len(merged)}")
for p in ("dev_open", "wireless_send_event", "dev_set_mtu", "current_work",
          "ieee80211_register_hw", "get_wiphy_regdom", "module_layout"):
    src = "exports" if p in expo else ("versions" if p in vers else ("vmlinux" if p in vml else "MISSING"))
    v = merged.get(p)
    print(f"  {p:28s} {('0x%08x' % v[0]) if v else '-':>12}  {src}")
PY

echo
echo "=== 2. build qca_cld3 ==="
rm -f "$Q/qca_cld3_peach_v2.ko" "$Q/qca_cld3_peach_v2.o" "$Q/qca_cld3_peach_v2.mod.o" \
      "$Q/qca_cld3_peach_v2.mod" "$Q/Module.symvers" "$Q/modules.order" 2>/dev/null || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error" -j"$(nproc)" modules 2>&1 | tail -8

echo
echo "=== 3. build wonder ==="
rm -f "$WD/wonder.ko" "$WD/wonder.o" "$WD/wonder.mod.o" "$WD/wonder.mod" "$WD/Module.symvers" 2>/dev/null || true
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$WD" CONFIG_ANDROID_WONDER=m \
  KCFLAGS="-Wno-error" -j"$(nproc)" modules 2>&1 | tail -10

echo
echo "=== 4. strip + report ==="
mkdir -p "$HOME/build/ko-out-6118"
for pair in "$Q/qca_cld3_peach_v2.ko:qca_cld3_peach_v2" "$WD/wonder.ko:wonder"; do
  src=${pair%%:*}; name=${pair##*:}
  [ -f "$src" ] || { echo "$name MISSING"; continue; }
  cp "$src" "$HOME/build/ko-out-6118/$name.ko.debug"
  "$CL/llvm-strip" --strip-debug "$HOME/build/ko-out-6118/$name.ko.debug" -o "$HOME/build/ko-out-6118/$name.ko"
  printf '%-28s %6.1f MB  ' "$name" "$(stat -c%s "$HOME/build/ko-out-6118/$name.ko" | awk '{print $1/1048576}')"
  modinfo "$HOME/build/ko-out-6118/$name.ko" | sed -n 's/^vermagic: *//p' | head -1
done
ls -la "$HOME/build/ko-out-6118/"*.ko 2>/dev/null | grep -v debug
