import pathlib

TARGETS = [
    pathlib.Path(str(pathlib.Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c"),
    pathlib.Path("/mnt/g/airdrop/tools/patch-qcacld-wonder-export.py"),
]

OLD = (" * and export it as `wondertap_provider_get`, which wonder.ko picks up with\n"
       " * symbol_get() -- see tools/patch-wonder-direct-provider.py. */\n")
NEW = (" * and export it as `wondertap_provider_get`, which wonder.ko imports\n"
       " * directly -- see tools/patch-wonder-direct-provider.py. */\n")

for p in TARGETS:
    t = p.read_text()
    if OLD in t:
        p.write_text(t.replace(OLD, NEW))
        print("%s: comment fixed" % p.name)
    else:
        print("%s: pattern not found (already ok?)" % p.name)
