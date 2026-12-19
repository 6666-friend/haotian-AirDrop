#!/usr/bin/env python3
"""Export the Wonder provider data from qca_cld3 instead of dropping it.

haotian's stock cnss2.ko has no Wonder support (no symbol, no string), so
`cnss_set_vendor_wonder_priv_data()` -- which is how the provider publishes
its component data -- resolves nowhere. The previous build stubbed it as a
no-op, which made `hdd_wondertap_register_provider()` log a fake success while
the data went nowhere.

This patch keeps the same contract but stores the data locally and exports it
as `wondertap_provider_get()`, which wonder.ko fetches with symbol_get().

Companion patch: tools/patch-wonder-direct-provider.py

Usage: patch-qcacld-wonder-export.py <wlan-popsicle root>
"""
import sys
from pathlib import Path

MARK = "wondertap_provider_get"

OLD = '''/* SPDX-License-Identifier: ISC */
/* Target CNSS always returns zero, including component_add failure. */
extern int cnss_set_vendor_wonder_priv_data(void *data);
'''

NEW = '''/* SPDX-License-Identifier: ISC */
/* Target CNSS always returns zero, including component_add failure. */
/* AirDrop: haotian's stock cnss2 does not export this hook (Xiaomi-only), so
 * the wonder consumer cannot reach us through the component framework: this
 * device has neither the DT provider node nor a cnss2 that forwards the data.
 * We keep the same publication contract but store the component data ourselves
 * and export it as `wondertap_provider_get`, which wonder.ko imports
 * directly -- see tools/patch-wonder-direct-provider.py. */
static struct hdd_wondertap_component_data *g_wonder_component_data;

int cnss_set_vendor_wonder_priv_data(void *data)
{
\tWRITE_ONCE(g_wonder_component_data, data);
\treturn 0;
}
EXPORT_SYMBOL(cnss_set_vendor_wonder_priv_data);

/**
 * wondertap_provider_get() - Return the published Wonder provider data.
 *
 * The layout is pinned by the BUILD_BUG_ONs in hdd_wondertap_register_provider():
 * version at offset 0, ops pointer at offset 8, total size 16 bytes -- which is
 * byte-identical to wonder's struct xiaomi_wonder_provider.
 *
 * Return: pointer to the published data, or NULL before publication.
 */
void *wondertap_provider_get(void)
{
\treturn READ_ONCE(g_wonder_component_data);
}
EXPORT_SYMBOL(wondertap_provider_get);
'''


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src = (Path(sys.argv[1]) / "qcacld-3.0" / "core" / "hdd" / "src"
           / "wlan_hdd_wondertap.c")
    text = src.read_text()

    if MARK in text:
        print("%s: export patch already applied" % src.name)
        return

    n = text.count(OLD)
    if n != 1:
        sys.exit("%s: expected 1 stub, found %d" % (src.name, n))
    src.write_text(text.replace(OLD, NEW))
    print("%s: provider export patch applied" % src.name)


if __name__ == "__main__":
    main()
