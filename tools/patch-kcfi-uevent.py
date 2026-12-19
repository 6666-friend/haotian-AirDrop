#!/usr/bin/env python3
"""Fix the one kCFI prototype drift we found in the cnss_wlan_driver ops table.

android-mainline's qcacld declares:

    void (*update_status)(struct pci_dev *pdev, enum cnss_driver_status status);

but Xiaomi's stock build used a plain 32-bit status:

    void (*update_status)(struct pci_dev *pdev, unsigned int status);

Both are ABI-identical, yet kCFI hashes the spelled type, so our rebuild was
called with the wrong type id and every WLAN firmware assert turned into a hard
kernel panic:

    CFI failure at cnss_pci_handle_mhi_sys_err+0x15c [cnss2]
      (target: pld_pcie_uevent+0x0/0xa0 [qca_cld3_peach_v2];
       expected type: 0x3ebc0611)

Stock id = 0x3ebc0611, ours was 0xd7ca499f. After this patch ours matches.
(pld_sdio / pld_usb / pld_pcie_fw_sim already use uint32_t, so only the PCIe
one diverges.)

Usage: patch-kcfi-uevent.py <wlan-popsicle root>
"""
import sys
from pathlib import Path


def patch(path, old, new, mark):
    p = Path(path)
    text = p.read_text()
    if mark in text:
        print("%s: already patched" % p.name)
        return
    n = text.count(old)
    if n != 1:
        sys.exit("%s: expected 1 occurrence, found %d" % (p, n))
    p.write_text(text.replace(old, new))
    print("%s: patched" % p.name)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    root = Path(sys.argv[1])

    patch(root / "platform" / "inc" / "cnss2.h",
          "\tvoid (*update_status)(struct pci_dev *pdev,\n"
          "\t\t\t      enum cnss_driver_status status);\n",
          "\t/* AirDrop: stock Xiaomi build uses a plain 32-bit status; kCFI\n"
          "\t * hashes the spelled type, so this must match exactly. */\n"
          "\tvoid (*update_status)(struct pci_dev *pdev,\n"
          "\t\t\t      unsigned int status);\n",
          "unsigned int status);")

    patch(root / "qcacld-3.0" / "core" / "pld" / "src" / "pld_pcie.c",
          "static void pld_pcie_uevent(struct pci_dev *pdev,\n"
          "\t\t\t    enum cnss_driver_status status)\n",
          "/* AirDrop: must match struct cnss_wlan_driver.update_status, which in\n"
          " * the stock build takes a plain 32-bit status (kCFI checks the type). */\n"
          "static void pld_pcie_uevent(struct pci_dev *pdev, uint32_t status)\n",
          "pld_pcie_uevent(struct pci_dev *pdev, uint32_t status)")


if __name__ == "__main__":
    main()
