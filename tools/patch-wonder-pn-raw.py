#!/usr/bin/env python3
"""Deliver REO PN-error frames of the Wonder passthrough vdev to the host.

The passthrough protocol hands raw 802.11 frames to wonder.ko.  Frames that the
hardware flags as PN check failures (AWDL's per-peer encryption) were dropped in
dp_rx_pn_error_handle(); the Xiaomi patch only delivered invalid-peer and REO
MSDU-buffer frames raw.  Here the PN-error path for the passthrough vdev walks
the same MSDU link-descriptor list and hands every valid MSDU to
dp_rx_deliver_raw_passthru(), falling back to the old drop otherwise.
"""
from pathlib import Path

F = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx_err.c")
t = F.read_text()

if "dp_wonder_rx_pn_raw" in t:
    print("already patched")
    raise SystemExit(0)

FUNC = r'''
#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
/* Deliver REO PN-error frames of the Wonder raw vdev to the host. */
static uint32_t
dp_wonder_rx_pn_raw(struct dp_soc *soc, hal_ring_desc_t ring_desc,
		    struct hal_rx_mpdu_desc_info *mpdu_desc_info,
		    uint8_t *mac_id, struct dp_vdev *vdev)
{
	uint32_t rx_bufs_used = 0;
	void *link_desc_va;
	struct hal_buf_info buf_info;
	struct dp_pdev *pdev;
	struct hal_rx_msdu_list msdu_list;
	int i;
	uint8_t *tlvs;
	u32 length, padding, total;
	int delivery_status;
	struct rx_desc_pool *rx_desc_pool;
	struct dp_rx_desc *rx_desc;
	qdf_nbuf_t nbuf;
	/* First field in REO Dst ring Desc is buffer_addr_info */
	void *buf_addr_info = ring_desc;
	struct buffer_addr_info cur_link_desc_addr_info = { 0 };
	struct buffer_addr_info next_link_desc_addr_info = { 0 };
	static qdf_atomic_t seen;

	hal_rx_reo_buf_paddr_get(soc->hal_soc, ring_desc, &buf_info);
	hal_rx_buf_cookie_rbm_get(soc->hal_soc, (uint32_t *)ring_desc, &buf_info);
	link_desc_va = dp_rx_cookie_2_link_desc_va(soc, &buf_info);
	if (!link_desc_va)
		return rx_bufs_used;

more_msdu_link_desc:
	hal_rx_msdu_list_get(soc->hal_soc, link_desc_va, &msdu_list,
			     &mpdu_desc_info->msdu_count);

	for (i = 0; i < mpdu_desc_info->msdu_count; i++) {
		rx_desc = soc->arch_ops.dp_rx_desc_cookie_2_va(
						soc, msdu_list.sw_cookie[i]);
		qdf_assert_always(rx_desc);

		*mac_id = rx_desc->pool_id;
		pdev = dp_get_pdev_for_lmac_id(soc, rx_desc->pool_id);
		if (!pdev) {
			dp_rx_err_debug("%pK: pdev is null for pool_id = %d",
					soc, rx_desc->pool_id);
			return rx_bufs_used;
		}
		if (!dp_rx_desc_check_magic(rx_desc)) {
			dp_rx_err_err("%pK: Invalid rx_desc cookie=%d",
				      soc, msdu_list.sw_cookie[i]);
			return rx_bufs_used;
		}

		nbuf = rx_desc->nbuf;
		rx_desc_pool = &soc->rx_desc_buf[rx_desc->pool_id];
		dp_rx_buf_smmu_mapping_lock(soc);
		dp_rx_nbuf_unmap_pool(soc, rx_desc_pool, nbuf);
		rx_desc->unmapped = 1;
		dp_rx_buf_smmu_mapping_unlock(soc);
		rx_desc->rx_buf_start = qdf_nbuf_data(nbuf);
		rx_bufs_used++;

		tlvs = qdf_nbuf_data(nbuf);
		padding = hal_rx_msdu_end_l3_hdr_padding_get(soc->hal_soc, tlvs);
		length = hal_rx_msdu_start_msdu_len_get(soc->hal_soc, tlvs);
		total = soc->rx_pkt_tlv_size + padding + length;
		if (!hal_rx_attn_msdu_done_get(soc->hal_soc, tlvs) ||
		    hal_rx_tlv_mpdu_fcs_err_get(soc->hal_soc, tlvs) ||
		    hal_rx_tlv_mpdu_len_err_get(soc->hal_soc, tlvs) ||
		    length < 24 || total <= length ||
		    dp_rx_check_pkt_len(soc, total) ||
		    total > qdf_nbuf_len(nbuf)) {
			dp_rx_buffer_pool_nbuf_free(soc, nbuf, *mac_id);
		} else {
			qdf_nbuf_set_pktlen(nbuf, total);
			qdf_nbuf_set_next(nbuf, NULL);
			qdf_nbuf_set_rx_chfrag_start(nbuf, 1);
			qdf_nbuf_set_rx_chfrag_end(nbuf, 1);
			dp_rx_skip_tlvs(soc, nbuf, padding);
			qdf_nbuf_set_raw_frame(nbuf, 1);
			delivery_status = dp_rx_deliver_raw_passthru(vdev, nbuf,
								     NULL, 0);
			if (qdf_atomic_inc_return(&seen) <= 12)
				pr_info("Wonder raw PN RX vdev %u len %u delivery %d\n",
					vdev->vdev_id, length, delivery_status);
		}
		dp_rx_add_to_free_desc_list(&pdev->free_list_head,
					    &pdev->free_list_tail, rx_desc);
	}

	hal_rx_get_next_msdu_link_desc_buf_addr_info(
			link_desc_va, &next_link_desc_addr_info);
	if (hal_rx_is_buf_addr_info_valid(&next_link_desc_addr_info)) {
		hal_rx_clear_next_msdu_link_desc_buf_addr_info(link_desc_va);
		dp_rx_link_desc_return_by_addr(soc, buf_addr_info,
					       HAL_BM_ACTION_PUT_IN_IDLE_LIST);
		hal_rx_buffer_addr_info_get_paddr(&next_link_desc_addr_info,
						  &buf_info);
		hal_rx_buf_cookie_rbm_get(soc->hal_soc,
					  (uint32_t *)&next_link_desc_addr_info,
					  &buf_info);
		cur_link_desc_addr_info = next_link_desc_addr_info;
		buf_addr_info = &cur_link_desc_addr_info;
		link_desc_va = dp_rx_cookie_2_link_desc_va(soc, &buf_info);
		goto more_msdu_link_desc;
	}
	dp_rx_link_desc_return_by_addr(soc, buf_addr_info,
				       HAL_BM_ACTION_PUT_IN_IDLE_LIST);
	return rx_bufs_used;
}
#endif

'''

anchor = "/**\n * dp_rx_pn_error_handle() - Handles PN check errors"
assert anchor in t, "anchor for function insertion not found"
t = t.replace(anchor, FUNC + anchor, 1)

# --- hook into dp_rx_pn_error_handle
old_sig = """	uint32_t rx_bufs_used = 0;
	struct dp_txrx_peer *txrx_peer;
	bool peer_pn_policy = false;
	dp_txrx_ref_handle txrx_ref_handle = NULL;
"""
new_sig = """	uint32_t rx_bufs_used = 0;
	struct dp_txrx_peer *txrx_peer;
	bool peer_pn_policy = false;
	dp_txrx_ref_handle txrx_ref_handle = NULL;
#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
	struct dp_vdev *wvdev = NULL;
#endif
"""
assert old_sig in t
t = t.replace(old_sig, new_sig, 1)

old_peer = """		dp_txrx_peer_unref_delete(txrx_ref_handle, DP_MOD_ID_RX_ERR);
	}
	dp_rx_err_err("%pK: Packet received with PN error", soc);
"""
new_peer = """#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
		if (txrx_peer->vdev &&
		    txrx_peer->vdev->opmode == wlan_op_mode_passthrough &&
		    txrx_peer->vdev->rx_decap_type == htt_cmn_pkt_type_raw &&
		    txrx_peer->vdev->osif_rx)
			wvdev = dp_vdev_get_ref_by_id(soc,
					txrx_peer->vdev->vdev_id,
					DP_MOD_ID_RX_ERR);
#endif
		dp_txrx_peer_unref_delete(txrx_ref_handle, DP_MOD_ID_RX_ERR);
	}
#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
	if (wvdev) {
		rx_bufs_used = dp_wonder_rx_pn_raw(soc, ring_desc,
						   mpdu_desc_info, mac_id, wvdev);
		dp_vdev_unref_delete(soc, wvdev, DP_MOD_ID_RX_ERR);
		return rx_bufs_used;
	}
#endif
	dp_rx_err_err("%pK: Packet received with PN error", soc);
"""
assert old_peer in t
t = t.replace(old_peer, new_peer, 1)

F.write_text(t)
print("patched", F)
