#!/usr/bin/env python3
"""Search for the prototype whose kCFI type id equals the stock qca_cld3's
pld_pcie_uevent id (0x3ebc0611).  Our rebuild hashed to 0xd7ca499f, so the
prototype changed somewhere between Xiaomi's qcacld and the popsicle tree.
"""
import itertools

import importlib.util

spec = importlib.util.spec_from_file_location("kb", "/mnt/g/airdrop/tools/kcfi-brute.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

PTRS = [
    "struct device *",
    "struct pci_dev *",
    "void *",
    "struct platform_device *",
    "struct pld_context *",
    "struct hdd_context *",
]
SECONDS = [
    "enum cnss_driver_status",
    "enum pld_bus_event",
    "int",
    "unsigned int",
    "unsigned long",
    "u64",
]
RETS = ["void", "int"]

seen = {}
hits = []


def probe(ret, params):
    key = (ret, params)
    if key in seen:
        return seen[key]
    tid = m.typeid_of(ret, list(params))
    seen[key] = tid
    if tid == m.TARGET:
        hits.append(key)
        print("MATCH  %s f(%s)" % (ret, ", ".join(params)), flush=True)
    return tid


total = 0
# arity 1
for ret in RETS:
    for p in PTRS + SECONDS:
        probe(ret, (p,))
        total += 1
# arity 2: pointer first
for ret in RETS:
    for p in PTRS:
        for q in SECONDS:
            probe(ret, (p, q))
            total += 1
# arity 3: pointer first, two scalars
for ret in RETS:
    for p in PTRS:
        for q in SECONDS:
            for r in SECONDS[:4]:
                probe(ret, (p, q, r))
                total += 1

print("\nprobed %d candidates, %d match(es)" % (total, len(hits)))
for h in hits:
    print("  %s f(%s)" % (h[0], ", ".join(h[1])))
