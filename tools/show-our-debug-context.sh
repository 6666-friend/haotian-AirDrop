#!/usr/bin/env bash
T=/home/<user>/build/wlan-popsicle
cd "$T" || exit 1
for s in "wt-init FAIL" "Wonder TX comp" "Wonder raw RX hdr" "Wonder raw TX hdr" \
         "wt peer caps" "ADD_STA_RSP status ok" "WonderTap fixed rate applied" \
         "small frame beyond cap" "pre-wait" "post-wait"; do
  echo "##### $s"
  grep -rn -B4 -A4 -- "$s" qcacld-3.0 qca-wifi-host-cmn 2>/dev/null | head -30
done
