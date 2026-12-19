#!/usr/bin/env bash
set -eu
Q="$HOME/build/wlan-popsicle/qcacld-3.0"
F="$Q/core/hdd/src/wlan_hdd_cfg80211.c"
G="$HOME/build/gki-6.6.57"; OUT="$HOME/build/out-gki"; W="$HOME/build/wlan-popsicle"
CL="$HOME/build/superproject/prebuilts/clang/host/linux-x86/clang-r510928/bin"
export PATH="$CL:$PATH"; export LOCALVERSION=

python3 - "$F" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1]); s = p.read_text()
old = "\twiphy->interface_modes |= BIT(NL80211_IFTYPE_NAN);"
new = ("\twiphy->interface_modes |= BIT(NL80211_IFTYPE_NAN);\n"
       "\t/* AirDrop: the band bitmap must accompany the NAN interface bit;\n"
       "\t * the device cfg80211 rejects NAN without 2GHz support, and the\n"
       "\t * generic setter for this is never reached in this build. */\n"
       "\twiphy->nan_supported_bands =\n"
       "\t\tBIT(NL80211_BAND_2GHZ) | BIT(NL80211_BAND_5GHZ);")
if old in s and "AirDrop: the band bitmap must accompany" not in s:
    s = s.replace(old, new, 1); p.write_text(s); print("patched: NAN bands set alongside the interface bit")
else:
    print("already patched or pattern missing")
PY

echo "=== rebuild ==="
LOG="$HOME/build/logs/nan-bands2.log"
make -C "$G" O="$OUT" ARCH=arm64 LLVM=1 \
  M="$Q" MODNAME=qca_cld3_peach_v2 CHIP_NAME=peach_v2 DEVNAME=peach_v2 \
  WLAN_ROOT="$Q" WLAN_COMMON_ROOT=cmn \
  WLAN_FW_API="$W/fw-api" WLAN_PLATFORM_INC="$W/platform/inc" \
  CONFIG_QCA_WIFI_ISOC=0 CONFIG_QCA_WIFI_2_0=1 \
  CONFIG_WLAN_FEATURE_WONDER_PASSTHROUGH=y \
  KCFLAGS="-Wno-error -DCONFIG_DEBUG_INFO_BTF_MODULES=1" \
  -j"$(nproc)" modules > "$LOG" 2>&1 || { echo BUILD-FAILED; tail -10 "$LOG"; exit 1; }
echo "compiled: $(grep -c 'CC \[M\]' "$LOG")"
KO="$Q/qca_cld3_peach_v2.ko"
cp "$KO" "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug"
"$CL/llvm-strip" --strip-debug "$HOME/build/ko-out/qca_cld3_peach_v2.ko.debug" \
  -o "$HOME/build/ko-out/qca_cld3_peach_v2.ko"
cp "$HOME/build/ko-out/qca_cld3_peach_v2.ko" /mnt/g/airdrop/artifacts/build/qca_cld3_peach_v2.ko
echo done
