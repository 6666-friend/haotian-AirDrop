#!/usr/bin/env python3
"""Port the 2026-12-13 MiAirDrop driver fixes that our port predates:
   1) dp_be_tx.c: wonder_ast_override (send raw unicast via the peer's AST entry)
   2) wlan_hdd_wondertap.c: rate-adaptation capability bit + rate mask support
"""
from pathlib import Path

PATCH = Path("/mnt/g/airdrop/artifacts/wlan-new.patch").read_text()

# ---------- dp_be_tx.c ----------
F = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/be/dp_be_tx.c")
t = F.read_text()
if "wonder_ast_override" not in t:
    s = PATCH.index("+#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH\n+/*\n+ * MiAirDrop: send a raw unicast data frame")
    e = PATCH.index("+#endif\n+\n QDF_STATUS\n dp_tx_hw_enqueue_be", s)
    block = PATCH[s:e]
    block = "\n".join(l[1:] for l in block.splitlines()) + "\n\n"
    anchor = "QDF_STATUS\ndp_tx_hw_enqueue_be(struct dp_soc *soc, struct dp_vdev *vdev,"
    assert anchor in t
    t = t.replace(anchor, block + anchor, 1)
    old = """	hal_tx_desc_cached = (void *)cached_desc;

	if (dp_sawf_tag_valid_get(tx_desc->nbuf)) {"""
    new = """#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
	if (READ_ONCE(wonder_ast_override) && !tx_exc_metadata &&
	    vdev->opmode == wlan_op_mode_passthrough)
		dp_tx_passthru_peer_ast(soc, vdev, tx_desc, &ast_idx, &ast_hash);
#endif
	hal_tx_desc_cached = (void *)cached_desc;

	if (dp_sawf_tag_valid_get(tx_desc->nbuf)) {"""
    assert old in t
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("dp_be_tx.c: ast override ported")
else:
    print("dp_be_tx.c already has ast override")

# ---------- wlan_hdd_wondertap.c ----------
F = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c")
t = F.read_text()
if "wonder_rate_adaptation" not in t:
    t = t.replace("""	struct wt_rate_cache rate_mask;
	u8 peer_gi;""", """	struct wt_rate_cache rate_mask;
	bool rate_adaptation;
	u8 peer_gi;""", 1)

    s = PATCH.index("+/*\n+ * MiAirDrop: rate adaptation mode is experimental.")
    e = PATCH.index("+static int\n+hdd_wondertap_map_bandwidth(", s)
    block = PATCH[s:e]
    block = "\n".join(l[1:] for l in block.splitlines()) + "\n"
    anchor = "static int\nhdd_wondertap_map_bandwidth(enum wondertap_rate_bw bandwidth,"
    assert anchor in t
    t = t.replace(anchor, block + anchor, 1)

    old = """	if (params->rate_adaptation_enable || params->amsdu_enable ||
	    params->ampdu_enable)
		return -EOPNOTSUPP;
"""
    new = """	/* Xiaomi wlan_hdd_wondertap_init accepts these and only logs them; rate
	 * adaptation is handled in start (no fixed vdev rate). */
	hdd_debug("wondertap init ra %u ampdu %u amsdu %u", params->rate_adaptation_enable,
		  params->ampdu_enable, params->amsdu_enable);
"""
    assert old in t
    t = t.replace(old, new, 1)

    old = """	ret = hdd_wondertap_apply_and_cache_rate(instance, adapter, &params->tx_rate);
	if (ret)
		WT_FAIL();
"""
    new = """	if (params->rate_adaptation_enable && READ_ONCE(wonder_rate_adaptation)) {
		ret = hdd_wondertap_cache_rate_mask(instance, &params->tx_rate_mask,
						    params->tx_rate.gi);
		if (ret)
			WT_FAIL();
	} else {
		ret = hdd_wondertap_apply_and_cache_rate(instance, adapter, &params->tx_rate);
		if (ret)
			WT_FAIL();
	}
"""
    assert old in t
    t = t.replace(old, new, 1)

    old = """	result.raw_bits = 0x1f02 | nss << 15;
	if (provider->hdd_ctx->passthru_caps & BIT(0))
		result.raw_bits |= 0x2000;
	result.maximum_channel_switch_time_us = 50000;"""
    new = """	result.raw_bits = 0x1f02 | nss << 15;
	if (provider->hdd_ctx->passthru_caps & BIT(0))
		result.raw_bits |= 0x2000;
	/* Xiaomi: firmware service 506 (passthrough rate adaptation/A-MPDU)
	 * adds 0x81; start then leaves the rate to the firmware per peer. */
	if (provider->hdd_ctx->passthru_caps & BIT(1))
		result.raw_bits |= 0x81;
	result.maximum_channel_switch_time_us = 50000;"""
    assert old in t
    t = t.replace(old, new, 1)

    F.write_text(t)
    print("wlan_hdd_wondertap.c: rate adaptation support ported")
else:
    print("wlan_hdd_wondertap.c already updated")
