#!/usr/bin/env python3
"""Experiment: clamp the Wonder channel bandwidth from a module parameter.
   /sys/module/wonder/parameters/bw_override: -1 keep, 0=20MHz, 1=40MHz, 2=80MHz.
"""
from pathlib import Path

F = Path(str(Path.home()) + "/build/wonder-6.6/nl80211_ven_cmd.c")
t = F.read_text()
if "bw_override" not in t:
    if "#include <linux/module.h>" not in t:
        t = t.replace('#include <net/cfg80211.h>',
                      '#include <linux/module.h>\n#include <net/cfg80211.h>', 1)
    old = """	params.freq = nla_get_u32(tb[WONDER_VEN_ATTR_CHANNEL_FREQ]);
	params.bandwidth = nla_get_u16(tb[WONDER_VEN_ATTR_CHANNEL_BANDWIDTH]);"""
    new = """	params.freq = nla_get_u32(tb[WONDER_VEN_ATTR_CHANNEL_FREQ]);
	params.bandwidth = nla_get_u16(tb[WONDER_VEN_ATTR_CHANNEL_BANDWIDTH]);
	if (bw_override >= 0 && bw_override < params.bandwidth)
		params.bandwidth = bw_override;"""
    assert old in t, "anchor missing"
    t = t.replace(old, new, 1)
    # add the parameter definition right before the set_frequency function
    anchor = "static int wonder_vendor_cmd_set_frequency(struct wiphy *wiphy,"
    decl = """static int bw_override = -1;
module_param(bw_override, int, 0644);
MODULE_PARM_DESC(bw_override, "Experiment: clamp channel bandwidth (-1 keep, 0=20, 1=40, 2=80)");

"""
    assert anchor in t
    t = t.replace(anchor, decl + anchor, 1)
    F.write_text(t)
    print("wonder ven cmd bw override patched")
else:
    print("already patched")
