#!/usr/bin/env bash
T=/home/<user>/build/wlan-popsicle
P=/mnt/g/airdrop/artifacts/wlan-new.patch
for s in "wt-init FAIL" "Wonder raw invalid-peer RX" "Wonder REO input" "Wonder raw REO RX" \
         "Wonder TX trace" "Wonder TX comp" "Wonder raw RX hdr" "Wonder raw TX hdr" \
         "wt peer caps" "ADD_STA_RSP status ok" "WonderTap fixed rate applied" \
         "small frame beyond cap" "Wonder raw" "WT_FAIL" "pre-wait" "post-wait" "Wonder ctx"; do
  n=$(grep -rn -- "$s" "$T/qcacld-3.0" "$T/qca-wifi-host-cmn" 2>/dev/null | wc -l)
  p=$(grep -c -- "$s" "$P" 2>/dev/null)
  echo "$n tree  $p patch  :: $s"
done
