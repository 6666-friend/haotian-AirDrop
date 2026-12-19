#!/system/bin/sh
# KernelSU installer for the haotian firmware module.
[ "$KSU" = true ] || abort 'Install with KernelSU.'
[ "$ARCH" = arm64 ] || abort 'arm64 only.'

. "$MODPATH/config.sh"

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/preinit/bin/fw_select" 0 0 0755
set_perm "$MODPATH/bin/xos_bridge" 0 0 0755
set_perm "$MODPATH/bin/injectrc" 0 0 0755
set_perm "$MODPATH/controller.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm_recursive "$MODPATH/firmware" 0 0 0755 0644 u:object_r:firmware_file:s0

# A fresh install is a retry: drop the fallback markers.
rm -f "$FW_STATE/pending" "$FW_STATE/skipped" 2>/dev/null

if [ ! -f "$MODPATH/firmware/peach/amss20.bin" ]; then
    ui_print 'WARNING: firmware/peach/amss20.bin is missing.'
    ui_print 'The stock firmware stays in use until you drop the donor'
    ui_print 'amss20.bin into /data/adb/modules/haotian_peach_fw/firmware/peach/'
    ui_print 'and reboot.'
else
    ui_print 'Donor firmware present; takes effect after a normal reboot.'
fi
