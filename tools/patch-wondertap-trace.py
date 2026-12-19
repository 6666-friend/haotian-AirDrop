#!/usr/bin/env python3
"""Add a line-number trace to every failure exit of hdd_wondertap_init().

Every error path in that function does `goto destroy_intf;`, so replacing those
with a macro that logs __LINE__ and the return value tells us exactly which
step failed -- one device run instead of a bisect.

Revert with:  git -C <wlan-popsicle> checkout qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c

Usage: patch-wondertap-trace.py <wlan-popsicle root>
"""
import sys
from pathlib import Path

MARK = "WT_FAIL"

MACRO = """
/* AirDrop debug: report which step of hdd_wondertap_init() failed. */
#define WT_FAIL() do { \\
	hdd_info("wt-init FAIL line %d ret %d", __LINE__, ret); \\
	goto destroy_intf; \\
} while (0)
"""


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    p = (Path(sys.argv[1]) / "qcacld-3.0" / "core" / "hdd" / "src"
         / "wlan_hdd_wondertap.c")
    text = p.read_text()
    if MARK in text:
        print("already patched")
        return

    anchor = "hdd_wondertap_init(void **handle, const struct wondertap_init_params *params)\n"
    if anchor not in text:
        sys.exit("init function not found")

    # Rewrite the gotos FIRST: the macro body itself contains the original
    # "goto destroy_intf;" and must not be rewritten into recursion.
    n = text.count("goto destroy_intf;")
    if n == 0:
        sys.exit("no destroy_intf exits found")
    text = text.replace("goto destroy_intf;", "WT_FAIL();")
    text = text.replace(anchor, MACRO + anchor, 1)
    p.write_text(text)
    print("patched %d failure exits with line tracing" % n)


if __name__ == "__main__":
    main()
