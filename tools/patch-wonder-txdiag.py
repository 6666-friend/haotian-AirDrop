#!/usr/bin/env python3
"""Instrumentation for the unicast-TX question:
  1) log every small (unicast data) TX at stage 0/3/4, beyond the 12-frame cap
  2) log the passthrough ADD_STA response status
"""
from pathlib import Path

T = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c")
t = T.read_text()
if "small frame beyond cap" not in t:
    old = """	count = qdf_atomic_inc_return(&counts[stage]);
	if (count > 12)
		goto out;
	nbuf = desc->nbuf;
	pr_info("Wonder TX trace stage %u count %d id %u flags %#x frame %u notify %u peer %u result %u len %u\\n","""
    new = """	nbuf = desc->nbuf;
	count = qdf_atomic_inc_return(&counts[stage]);
	/* small frame beyond cap: unicast data (SYN/SYN-ACK/ACK) diagnostics */
	if (count > 12 && qdf_nbuf_len(nbuf) >= 160)
		goto out;
	if (count > 400)
		goto out;
	pr_info("Wonder TX trace stage %u count %d id %u flags %#x frame %u notify %u peer %u result %u len %u\\n","""
    assert old in t
    t = t.replace(old, new, 1)
    T.write_text(t)
    print("dp_tx.c patched")
else:
    print("dp_tx.c already patched")

W = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/wma/src/wma_wonder_passthru_peer.c")
w = W.read_text()
if "ADD_STA_RSP status" not in w:
    old = """	} else if (QDF_IS_STATUS_SUCCESS(params->status)) {
		sta->mlmStaContext.mlmState = eLIM_MLM_LINK_ESTABLISHED_STATE;
		sta->valid = 1;
	} else if (!params->updateSta) {"""
    new = """	} else if (QDF_IS_STATUS_SUCCESS(params->status)) {
		sta->mlmStaContext.mlmState = eLIM_MLM_LINK_ESTABLISHED_STATE;
		sta->valid = 1;
		pe_err("PASSTHRU: ADD_STA_RSP status ok for "QDF_MAC_ADDR_FMT" aid %d",
		       QDF_MAC_ADDR_REF(params->staMac), aid);
	} else if (!params->updateSta) {"""
    assert old in w
    w = w.replace(old, new, 1)
    W.write_text(w)
    print("wma_wonder_passthru_peer.c patched")
else:
    print("already patched")
