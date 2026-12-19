#!/usr/bin/env bash
set -eu
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
F="$Q/core/hdd/src/wlan_hdd_cfg80211.c"

python3 - "$F" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()
old = "\twiphy->interface_modes |= BIT(NL80211_IFTYPE_NAN);"
new = ("\t/* AirDrop: the device cfg80211 rejects a wiphy that advertises NAN\n"
       "\t * without all four NAN callbacks wired into ieee80211_ops; NAN is not\n"
       "\t * needed for AirDrop, so do not advertise it. */\n"
       "\t(void)wiphy;")
if old in s:
    if not pathlib.Path(str(p) + ".orig-airdrop").exists():
        pathlib.Path(str(p) + ".orig-airdrop").write_text(s)
    s = s.replace(old, new, 1)
    p.write_text(s)
    print("patched: NAN interface mode disabled")
else:
    print("already patched or pattern not found")
PY

echo
echo "=== verify ==="
grep -n -A4 'AirDrop: the device cfg80211 rejects' "$F" | head -8

echo
echo "=== incremental rebuild ==="
G="$HOME/build/gki-6.6.57"; OUT="$HOME/build/out-gki"; W="$HOME/build/wlan-popsicle"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"; export LOCALVERSION=
LOG="$HOME/build/logs/nan-patched.log"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules > "$LOG" 2>&1 || { echo BUILD-FAILED; tail -15 "$LOG"; exit 1; }
echo "compiled: $(grep -c 'CC \[M\]' "$LOG")"
tail -2 "$LOG"

KO="$Q/qca_cld3_peach_v2.ko"
cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
  -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
cp "$HOME/build/ko-out/qca_cld3_peach_v2.ko" /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko
modinfo "$HOME/build/ko-out/qca_cld3_peach_v2.ko" | grep -E 'vermagic|^name'
