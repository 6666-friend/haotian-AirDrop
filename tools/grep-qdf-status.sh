#!/usr/bin/env bash
cd /home/<user>/build/wlan-popsicle || exit 1
echo "=== qdf_status_t enum (first 20 values)"
F=$(grep -rln 'QDF_STATUS_E_PROTO' --include=*.h qca-wifi-host-cmn/qdf/ | head -1)
echo "file: $F"
grep -n 'QDF_STATUS_SUCCESS' -A24 "$F" | head -30
echo
echo "=== qdf_status_to_os_return mapping"
grep -rn 'qdf_status_to_os_return' -A30 --include=*.c qca-wifi-host-cmn/qdf/ | head -35
echo
echo "=== SME_CMD_VDEV_START_BSS_TIMEOUT"
grep -rn 'SME_CMD_VDEV_START_BSS_TIMEOUT' --include=*.h . | head -3
