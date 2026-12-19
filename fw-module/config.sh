# Shared constants for the haotian firmware module.
# Keep MODID in sync with: module.prop (id=), preinit/preinit.conf, and the
# FIRMWARE_DIR path hardcoded in preinit.conf.

MODID=haotian_peach_fw
FIRMWARE_DIR=/data/adb/modules/haotian_peach_fw/firmware
FW_STATE=/metadata/haotian_peach_fw

# The provider KOs and this firmware only work on the kernel they were built
# for; a kernel change needs a rebuild (insmod itself catches ABI drift too).
KERNEL_BASE=6.6.118-android15-8-gf72a02f47f4b-abogki551678766-4k
# GKI KMI generation. Android keeps the symbol CRCs stable inside one KMI
# generation, so a newer build of the same KMI is allowed to try (insmod
# rejects it, restores the stock driver and disables the module if it does not
# match). A new KMI generation (e.g. android16-x) still needs a rebuild.
KERNEL_KMI=android15-8

# Not used by this module, kept for the future driver-swap step.
STOCK_WLAN_KO=/vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko

# MiShare + the XOS binder instance the controller waits for.
PACKAGE=com.miui.mishare.connectivity
INSTANCE=com.domestic.xoscomm.IDomesticXOsComm/default
