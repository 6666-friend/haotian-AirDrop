#!/usr/bin/env bash
set -eu
SRC="$HOME/build/miairdrop-ref/kernel/wonder"
DST="$HOME/build/wonder-6.6"

rm -rf "$DST"
cp -a "$SRC" "$DST"
rm -rf "$DST/tests"

python3 - "$DST" <<'PY'
import pathlib, sys, re
dst = pathlib.Path(sys.argv[1])

# 1) drop the __iftd annotation (6.11+ only); plain void* cast is fine on 6.6
bc = dst / "band_config.c"
s = bc.read_text()
n1 = s.count("(const void __iftd __force *)")
s = s.replace("(const void __iftd __force *)", "(const void *)")
bc.write_text(s)
print(f"band_config.c: replaced {n1} __iftd casts")

# 2) remove the three emulate chanctx ops: with all three NULL mac80211
#    uses its own legacy chanctx emulation, which is what these helpers did.
m = dst / "mac80211.c"
s = m.read_text()
removed = 0
for line in (
    "\t.add_chanctx        = ieee80211_emulate_add_chanctx,\n",
    "\t.remove_chanctx     = ieee80211_emulate_remove_chanctx,\n",
    "\t.change_chanctx     = ieee80211_emulate_change_chanctx,\n",
):
    if line in s:
        s = s.replace(line, "")
        removed += 1
s = s.replace(
    "\t/* --- Mandatory Channel Context Hooks (emulated path) --- */\n",
    "\t/* Chanctx hooks omitted: mac80211 uses its own emulation on 6.6. */\n")
m.write_text(s)
print(f"mac80211.c: removed {removed} emulate chanctx ops")

# 3) platform_driver.remove changed from int to void in 6.11 (6.6 still int)
mn = dst / "main.c"
s = mn.read_text()
old_sig = "static void xiaomi_wonder_remove(struct platform_device *pdev)\n{"
new_sig = "/* 6.6: platform_driver.remove still returns int (changed to void in 6.11). */\nstatic int xiaomi_wonder_remove(struct platform_device *pdev)\n{"
if old_sig in s:
    s = s.replace(old_sig, new_sig, 1)
    # close: the function ends right before the of_device_id table
    marker = "\tof_node_put(ctx->provider_node);\n}\n"
    if marker in s:
        s = s.replace(marker, "\tof_node_put(ctx->provider_node);\n\n\treturn 0;\n}\n", 1)
        print("main.c: remove() -> int, added return 0")
    else:
        print("main.c: WARNING body end not found")
    mn.write_text(s)
else:
    print("main.c: remove signature already ok")

# 4) proc_handler gained "const struct ctl_table *" in 6.11; 6.6 wants non-const.
s = mn.read_text()
old = "static int xiaomi_wonder_enable(const struct ctl_table *table, int write,"
if old in s:
    s = s.replace(old, "static int xiaomi_wonder_enable(struct ctl_table *table, int write,", 1)
    mn.write_text(s)
    print("main.c: proc_handler table -> non-const (6.6)")
else:
    print("main.c: proc_handler already non-const")

# 5) ieee80211_ops.stop gained "bool suspended" in 6.11; 6.6 takes hw only.
s = m.read_text()
old = "static void wonder_stop(struct ieee80211_hw *hw, bool suspended)"
if old in s:
    s = s.replace(old, "static void wonder_stop(struct ieee80211_hw *hw)", 1)
    m.write_text(s)
    print("mac80211.c: wonder_stop -> single arg (6.6)")
else:
    print("mac80211.c: wonder_stop already single arg")

# 6) avoid two non-KMI vmlinux symbols whose genksyms CRC cannot be reproduced
#    from a rebuilt tree (their declarations pull in config-dependent structs):
#      dev_set_mtu, debugfs_lookup_and_remove
s = m.read_text()
old = "\treturn dev_set_mtu(dev, dev->max_mtu ? 1500 : INT_MAX);"
new = ("\t/* AirDrop: dev_set_mtu is not KMI-stable; set the MTU directly. */\n"
       "\tdev->mtu = dev->max_mtu ? 1500 : INT_MAX;\n"
       "\treturn 0;")
if old in s:
    s = s.replace(old, new, 1)
    m.write_text(s)
    print("mac80211.c: dev_set_mtu -> direct dev->mtu assignment")
else:
    print("mac80211.c: dev_set_mtu call not found (already patched?)")

dbg = dst / "debugfs.c"
s = dbg.read_text()
old = "void wonder_debugfs_exit(void)\n{\n\tdebugfs_lookup_and_remove(\"wonder\", NULL);\n}"
new = ("void wonder_debugfs_exit(void)\n"
       "{\n"
       "\t/* AirDrop: debugfs_lookup_and_remove is not KMI-stable here; use the\n"
       "\t * lookup/remove/dput trio, all covered by the device symbol table. */\n"
       "\tstruct dentry *d = debugfs_lookup(\"wonder\", NULL);\n"
       "\n"
       "\tif (d) {\n"
       "\t\tdebugfs_remove(d);\n"
       "\t\tdput(d);\n"
       "\t}\n"
       "}")
if old in s:
    s = s.replace(old, new, 1)
    if "#include <linux/dcache.h>" not in s:
        s = s.replace('#include <linux/debugfs.h>',
                      '#include <linux/debugfs.h>\n#include <linux/dcache.h>', 1)
    dbg.write_text(s)
    print("debugfs.c: debugfs_lookup_and_remove -> lookup/remove/dput")
else:
    print("debugfs.c: target function not found (already patched?)")
PY

echo
echo "=== verify ==="
grep -n '__iftd\|emulate_' "$DST"/*.c || echo "(no __iftd / emulate_ left)"
grep -n 'add_chanctx\|remove_chanctx\|change_chanctx' "$DST/mac80211.c" || echo "(no chanctx ops)"
