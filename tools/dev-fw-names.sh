#!/system/bin/sh
echo "=== requests for aux/phy/bdwlan/amss"
dmesg | grep -aiE 'aux_ucode|phy_ucode|bdwlan|amss' | tail -25
echo
echo "=== all ueventd firmware not-found lines (sorted names)"
dmesg | grep -a 'could not find firmware' | tail -10
