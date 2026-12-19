import importlib.util
import sys

spec = importlib.util.spec_from_file_location("kb", "/mnt/g/airdrop/tools/kcfi-brute.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

print("ours (pci_dev, enum) :", m.typeid_of("void", ("struct pci_dev *", "enum cnss_driver_status")))
print("device, enum         :", m.typeid_of("void", ("struct device *", "enum cnss_driver_status")))
print("void*, enum          :", m.typeid_of("void", ("void *", "enum cnss_driver_status")))
print("device, int          :", m.typeid_of("void", ("struct device *", "int")))
print("pci_dev, int         :", m.typeid_of("void", ("struct pci_dev *", "int")))
print("target               :", m.TARGET)
