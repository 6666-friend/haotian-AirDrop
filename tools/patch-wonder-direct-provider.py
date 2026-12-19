#!/usr/bin/env python3
"""Patch wonder.ko so it binds to qca_cld3 directly instead of through the
device tree + component framework.

Why: haotian's live DT has neither `google,wonder-drv-v1` (the Wonder master)
nor `qcom,cnss-vendor-wlan-wonder` (the provider), and its stock cnss2.ko has no
Wonder support at all. The upstream path (of_find_node_by_path -> component /
of_find_device_by_node) therefore can never succeed.

This patch keeps the DT path intact for devices that do have those nodes, and
adds a fallback used when no provider node exists:

    wonder  --symbol_get("wondertap_provider_get")-->  qca_cld3

The symbol is exported by wlan_hdd_wondertap.c (see patch on the qcacld side).

Run AFTER tools/port-wonder-66.sh (which re-copies main.c from the reference).

Usage: patch-wonder-direct-provider.py <wonder source dir>
"""
import sys
from pathlib import Path

MARK = "xiaomi_wonder_attach_direct"

HELPER = r'''
/* ---- AirDrop: direct qca_cld3 binding -------------------------------
 * haotian has no DT provider node and its stock cnss2 does not forward the
 * Wonder component data, so the component framework can never bind. Pull the
 * published provider data straight out of qca_cld3 instead.
 *
 * The symbol comes from wlan_hdd_wondertap.c and is resolved at load time, so
 * qca_cld3 must be loaded first (see tools/patch-qcacld-wonder-export.py).
 * symbol_get() is deliberately not used: this kernel does not export
 * __symbol_get to modules ("Unknown symbol __symbol_get").
 */
extern void *wondertap_provider_get(void);

static int xiaomi_wonder_attach_direct(struct xiaomi_wonder *ctx)
{
	const struct xiaomi_wonder_provider *p;
	void *data;
	int ret;

	data = wondertap_provider_get();
	if (!data) {
		pr_err("wonder: provider not published yet; load wonder after Wi-Fi is up\n");
		return -ENODEV;
	}
	p = data;
	if (p->version != WONDER_VERSION_XIAOMI_1_6_5 ||
	    !xiaomi_wonder_ops_complete(p->ops)) {
		pr_err("wonder: provider version %u / ops table not acceptable\n",
		       p->version);
		return -EPROTONOSUPPORT;
	}
	ret = wonder_attach_provider(ctx->wonder, p->ops,
				     (enum wondertap_ver)p->version);
	if (!ret)
		pr_info("wonder: bound directly to qca_cld3, provider version %u\n",
			p->version);
	return ret;
}

'''

PATCHES = [
    # 1. helper + extern, inserted before xiaomi_wonder_bind()
    ("static int xiaomi_wonder_bind(struct device *dev)",
     HELPER.lstrip("\n") + "static int xiaomi_wonder_bind(struct device *dev)"),

    # 2. probe: no provider node is no longer fatal
    ("""	ctx->provider_node = dev->of_node ?
		of_parse_phandle(dev->of_node, "wondertap-provider", 0) :
		(explicit_node ? of_node_get(*explicit_node) : NULL);
	if (!ctx->provider_node)
		return -ENODEV;
	ctx->wonder = wonder_mac80211_init();
	if (IS_ERR(ctx->wonder)) {
		ret = PTR_ERR(ctx->wonder);
		goto put_node;
	}
	platform_set_drvdata(pdev, ctx);
	component_match_add_release(dev, &match, xiaomi_wonder_release_of,
				    xiaomi_wonder_compare_of, of_node_get(ctx->provider_node));
	ret = component_master_add_with_match(dev, &xiaomi_wonder_master_ops, match);
	if (ret)
		goto free_wonder;""",
     """	ctx->provider_node = dev->of_node ?
		of_parse_phandle(dev->of_node, "wondertap-provider", 0) :
		(explicit_node ? of_node_get(*explicit_node) : NULL);
	ctx->wonder = wonder_mac80211_init();
	if (IS_ERR(ctx->wonder)) {
		ret = PTR_ERR(ctx->wonder);
		goto put_node;
	}
	platform_set_drvdata(pdev, ctx);
	if (ctx->provider_node) {
		component_match_add_release(dev, &match, xiaomi_wonder_release_of,
					    xiaomi_wonder_compare_of,
					    of_node_get(ctx->provider_node));
		ret = component_master_add_with_match(dev, &xiaomi_wonder_master_ops,
						      match);
		if (ret)
			goto free_wonder;
	} else {
		ret = xiaomi_wonder_attach_direct(ctx);
		if (ret)
			goto free_wonder;
	}"""),

    # 3. sysctl failure path must not touch the component framework in direct mode
    ("""		ret = -ENOMEM;
		component_master_del(dev, &xiaomi_wonder_master_ops);
		goto free_wonder;""",
     """		ret = -ENOMEM;
		if (ctx->provider_node)
			component_master_del(dev, &xiaomi_wonder_master_ops);
		else
			wonder_detach_provider(ctx->wonder);
		goto free_wonder;"""),

    # 4. remove()
    ("""	unregister_net_sysctl_table(ctx->sysctl);
	component_master_del(&pdev->dev, &xiaomi_wonder_master_ops);
	wonder_mac80211_exit(ctx->wonder);""",
     """	unregister_net_sysctl_table(ctx->sysctl);
	if (ctx->provider_node)
		component_master_del(&pdev->dev, &xiaomi_wonder_master_ops);
	else
		wonder_detach_provider(ctx->wonder);
	wonder_mac80211_exit(ctx->wonder);"""),

    # 5. module_init: create the master even without a DT node
    ("""	node = of_find_node_by_path(provider_path);
	if (!node) {
		ret = -ENODEV;
		goto unregister_driver;
	}""",
     """	node = of_find_node_by_path(provider_path);
	if (!node) {
		/* AirDrop: no DT provider node on this device. Create the master
		 * anyway and let probe bind straight to qca_cld3. */
		pr_info("wonder: no DT node %s, using direct qca_cld3 binding\\n",
			provider_path);
		explicit_master = platform_device_register_data(NULL, "xiaomi-wonder",
							       PLATFORM_DEVID_NONE,
							       NULL, 0);
		if (IS_ERR(explicit_master)) {
			ret = PTR_ERR(explicit_master);
			explicit_master = NULL;
			goto unregister_driver;
		}
		return 0;
	}"""),

    # 6. module_exit: platform_data may be NULL now
    ("""	if (explicit_master) {
		struct device_node *node =
			*(struct device_node **)explicit_master->dev.platform_data;

		platform_device_unregister(explicit_master);
		of_node_put(node);
	}""",
     """	if (explicit_master) {
		if (explicit_master->dev.platform_data) {
			struct device_node *node =
				*(struct device_node **)explicit_master->dev.platform_data;

			platform_device_unregister(explicit_master);
			of_node_put(node);
		} else {
			platform_device_unregister(explicit_master);
		}
	}"""),
]


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    src = Path(sys.argv[1]) / "main.c"
    text = src.read_text()

    if MARK in text:
        print("main.c: direct-provider patch already applied")
        return

    for old, new in PATCHES:
        n = text.count(old)
        if n != 1:
            sys.exit("main.c: expected exactly 1 match, found %d for:\n%s"
                     % (n, old.splitlines()[0]))
        text = text.replace(old, new)

    src.write_text(text)
    print("main.c: direct-provider patch applied (6 hunks)")
    print("  -> `grep -n xiaomi_wonder_attach_direct main.c` to verify")


if __name__ == "__main__":
    main()
