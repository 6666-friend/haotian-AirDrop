#!/usr/bin/env python3
"""Remove the temporary diagnostics added during the unicast-TX investigation.
Keeps the ported 2026-12-13 MiAirDrop fixes (AST override, rate adaptation)."""
from pathlib import Path

def edit(path, pairs, must=True):
    p = Path(path)
    t = p.read_text()
    changed = False
    for old, new in pairs:
        if old in t:
            t = t.replace(old, new, 1)
            changed = True
        elif must:
            raise SystemExit(f"anchor missing in {path}: {old[:70]!r}")
    p.write_text(t)
    print(("cleaned " if changed else "unchanged ") + path)

Q = str(Path.home()) + "/build/wlan-popsicle"

# --- dp_tx.c: drop our TX-completion print, restore dp_wonder_tx_trace ---
edit(Q + "/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c", [
 ("""	dp_wonder_tx_trace(soc, tx_desc, 3, ts->status);
	if (tx_desc->nbuf && qdf_nbuf_len(tx_desc->nbuf) < 160)
		pr_info("Wonder TX comp len %u status %u cnt %u mcs %u bw %u valid %u rssi %u peer %u tid %u\\n",
			(unsigned int)qdf_nbuf_len(tx_desc->nbuf), ts->status,
			ts->transmit_cnt, ts->mcs, ts->bw, ts->valid,
			ts->ack_frame_rssi, ts->peer_id, ts->tid);
""",
  """	dp_wonder_tx_trace(soc, tx_desc, 3, ts->status);
"""),
 ("""	nbuf = desc->nbuf;
	count = qdf_atomic_inc_return(&counts[stage]);
	/* small frame beyond cap: unicast data (SYN/SYN-ACK/ACK) diagnostics */
	if (count > 12 && qdf_nbuf_len(nbuf) >= 160)
		goto out;
	if (count > 400)
		goto out;
	pr_info("Wonder TX trace stage %u count %d id %u flags %#x frame %u notify %u peer %u result %u len %u\\n",""",
  """	count = qdf_atomic_inc_return(&counts[stage]);
	if (count > 12)
		goto out;
	nbuf = desc->nbuf;
	pr_info("Wonder TX trace stage %u count %d id %u flags %#x frame %u notify %u peer %u result %u len %u\\n","""),
])

# --- dp_rx.c: drop our raw RX header dump ---
edit(Q + "/qca-wifi-host-cmn/dp/wifi3.0/dp_rx.c", [
 ("""		qdf_nbuf_set_raw_frame(nbuf, 1);
		if (length < 160)
			pr_info("Wonder raw RX hdr len %u %*phN\\n", length, 40,
				qdf_nbuf_data(nbuf));
		delivery_status = dp_rx_deliver_raw_passthru(vdev, nbuf, NULL, 0);""",
  """		qdf_nbuf_set_raw_frame(nbuf, 1);
		delivery_status = dp_rx_deliver_raw_passthru(vdev, nbuf, NULL, 0);"""),
])

# --- wlan_hdd_tx_rx.c: drop our raw TX header dump + printk include ---
edit(Q + "/qcacld-3.0/core/hdd/src/wlan_hdd_tx_rx.c", [
 ("""	if (skb->len < 160)
		pr_info("Wonder raw TX hdr len %u %*phN\\n", skb->len, 40,
			skb->data);

""", ""),
 ("""#include <linux/ieee80211.h>
#include <linux/printk.h>
""", """#include <linux/ieee80211.h>
"""),
])

# --- wma_wonder_peer_caps.c: drop our caps print ---
edit(Q + "/qcacld-3.0/core/wma/src/wma_wonder_peer_caps.c", [
 ("""out:
	if (!ret)
		pe_err("wt peer caps: width %u nss %u ht %d vht %d he %d mode %u maxTxPower %d freq %u sess_width %u",
		       params->ch_width, params->nss, ht_enabled, vht_enabled,
		       he_enabled, mode, params->maxTxPower, session->curr_op_freq,
		       session->ch_width);
	qdf_mem_free(scratch);""",
  """out:
	qdf_mem_free(scratch);"""),
])

# --- wma_wonder_passthru_peer.c: drop our ADD_STA_RSP ok print ---
edit(Q + "/qcacld-3.0/core/wma/src/wma_wonder_passthru_peer.c", [
 ("""		sta->valid = 1;
		pe_err("PASSTHRU: ADD_STA_RSP status ok for "QDF_MAC_ADDR_FMT" aid %d",
		       QDF_MAC_ADDR_REF(params->staMac), aid);
	} else if (!params->updateSta) {""",
  """		sta->valid = 1;
	} else if (!params->updateSta) {"""),
])

# --- wlan_hdd_wondertap.c: restore hdd_debug fixed-rate message, drop WT_FAIL ---
edit(Q + "/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c", [
 ("""	pr_info("WonderTap fixed rate applied: preamble %u bw %u gi %u nss %u mcs %u code %#x\\n",
		params->preamble, params->bw, params->gi, params->nss,
		params->mcs, rate_code);""",
  """	hdd_debug("WonderTap fixed rate queued: preamble %u bw %u gi %u nss %u mcs %u code %#x",
		  params->preamble, params->bw, params->gi, params->nss,
		  params->mcs, rate_code);"""),
 ("""/* AirDrop debug: report which step of hdd_wondertap_init() failed. */
#define WT_FAIL() do { \\
	hdd_info("wt-init FAIL line %d ret %d", __LINE__, ret); \\
	goto destroy_intf; \\
} while (0)
""", ""),
])
# WT_FAIL(); -> goto destroy_intf;
p = Path(Q + "/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c")
t = p.read_text()
n = t.count("WT_FAIL();")
if n:
    t = t.replace("WT_FAIL();", "goto destroy_intf;")
    p.write_text(t)
    print(f"wlan_hdd_wondertap.c: replaced {n} WT_FAIL() with goto destroy_intf")

# --- wlan_hdd_main.c: drop our pre/post-wait context logs ---
edit(Q + "/qcacld-3.0/core/hdd/src/wlan_hdd_main.c", [
 ("""	hdd_info("wt pre-wait ctx: in_interrupt=%d in_softirq=%d preempt=0x%x "
		 "cookie=0x%x", in_interrupt(), in_softirq(), preempt_count(),
		 event->cookie);
	status = qdf_wait_for_event_completion(event, WLAN_PASSTHROUGH_CHANNEL_CHANGE_EVT);
	hdd_info("wt post-wait status=%d", status);""",
  """	status = qdf_wait_for_event_completion(event, WLAN_PASSTHROUGH_CHANNEL_CHANGE_EVT);"""),
])

# --- wonder: remove the bw_override experiment ---
p = Path(str(Path.home()) + "/build/wonder-6.6/nl80211_ven_cmd.c")
t = p.read_text()
for old, new in [
 ("""static int bw_override = -1;
module_param(bw_override, int, 0644);
MODULE_PARM_DESC(bw_override, "Experiment: clamp channel bandwidth (-1 keep, 0=20, 1=40, 2=80)");

""", ""),
 ("""	if (bw_override >= 0 && bw_override < params.bandwidth)
		params.bandwidth = bw_override;
""", ""),
 ("""	if (bw_override >= 0 && bw_override < params.bw)
		params.bw = bw_override;
""", ""),
 ("""	if (bw_override >= 0 && bw_override < tx_rate_params.max_bw)
		tx_rate_params.max_bw = bw_override;
""", ""),
 ("""#include <linux/module.h>
#include <net/cfg80211.h>""", """#include <net/cfg80211.h>"""),
]:
    if old in t:
        t = t.replace(old, new, 1)
p.write_text(t)
print("wonder bw_override removed" if "bw_override" not in t else "wonder still has bw_override")
