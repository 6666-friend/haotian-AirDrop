#!/system/bin/sh
# Refresh the WLAN INI override that lives next to the candidate firmware.
#
# qcacld reads wlan/qca_cld/peach_v2/WCNSS_qcom_cfg.ini through the firmware
# loader, so with firmware_class.path pointing at our directory this copy wins
# over /vendor/firmware/... .  We only change one knob:
#
#   dp_rx_buffer_size=4096
#
# Reason (this is what MiAirDrop does, and it matters for AirDrop): with the
# stock 2048-byte RX buffers an A-MSDU from a Mac spans several buffers and
# arrives without its head.  The AWDL engine advertises Max MPDU 3895, so every
# MPDU has to fit in one buffer.
#
# Written every boot from the phone's own INI, so it follows system updates.
# Runs before the WLAN driver is started by the user-space controller, which is
# late enough: the driver loads long after post-fs-data.

MODDIR=${0%/*}
. "$MODDIR/config.sh"
# The kernel requests firmware in early-boot, after this script.
chcon -R u:object_r:firmware_file:s0 "$FIRMWARE_DIR" 2>/dev/null

INI_REL=wlan/qca_cld/peach_v2/WCNSS_qcom_cfg.ini
src=/vendor/firmware/$INI_REL
dst=$FIRMWARE_DIR/$INI_REL

[ -r "$src" ] || { echo "haotian_peach_fw: no $src, leaving the INI alone"; exit 0; }
mkdir -p "${dst%/*}" || exit 0
rm -f "$dst.tmp"

added=0
while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
    dp_rx_buffer_size=*) continue ;;
    END) [ "$added" = 1 ] || { echo 'dp_rx_buffer_size=4096'; added=1; } ;;
    esac
    printf '%s\n' "$line"
done <"$src" >"$dst.tmp" || exit 0
[ "$added" = 1 ] || echo 'dp_rx_buffer_size=4096' >>"$dst.tmp"

chmod 0755 "$FIRMWARE_DIR/wlan" "$FIRMWARE_DIR/wlan/qca_cld" "${dst%/*}" 2>/dev/null
chmod 0644 "$dst.tmp" 2>/dev/null
mv -f "$dst.tmp" "$dst" && echo "haotian_peach_fw: INI override written (dp_rx_buffer_size=4096)"
