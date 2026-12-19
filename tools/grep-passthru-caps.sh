#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== passthru_caps uses"
grep -rn 'passthru_caps' --include=*.c --include=*.h . | head -20
echo
echo "=== WMI service 506 / 0x1fa"
grep -rn '0x1fa\|506\|WMI_SERVICE_PASSTHRU\|PASSTHRU' --include=*.c --include=*.h qcacld-3.0 qca-wifi-host-cmn 2>/dev/null | grep -iE 'passthru|1fa|506' | head -20
