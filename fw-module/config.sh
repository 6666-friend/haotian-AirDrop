# Shared constants for the haotian firmware module.
# Keep MODID in sync with: module.prop (id=), preinit/preinit.conf, and the
# FIRMWARE_DIR path hardcoded in preinit.conf.

MODID=haotian_peach_fw
FIRMWARE_DIR=/data/adb/modules/haotian_peach_fw/firmware
FW_STATE=/metadata/haotian_peach_fw

# Informational only (logged by controller.sh, not a gate): the kernel the
# provider KOs were built for, and its GKI KMI generation. The module does not
# check the exact kernel string; Android keeps the symbol CRCs stable inside a
# KMI generation, so the driver keeps loading across system updates. A real
# ABI mismatch is caught by insmod, which restores the stock driver and
# disables the module (then a rebuild is needed, e.g. on a new KMI generation).
KERNEL_BASE=6.6.118-android15-8-gf72a02f47f4b-abogki551678766-4k
KERNEL_KMI=android15-8

# Not used by this module, kept for the future driver-swap step.
STOCK_WLAN_KO=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko

# MiShare + the XOS binder instance the controller waits for.
PACKAGE=com.miui.mishare.connectivity
INSTANCE=com.domestic.xoscomm.IDomesticXOsComm/default
