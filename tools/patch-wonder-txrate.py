#!/usr/bin/env python3
"""Log the rate/retry info of small TX frames from the firmware completion."""
from pathlib import Path

F = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c")
t = F.read_text()
if "Wonder TX comp len" not in t:
    old = """#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
	dp_wonder_tx_trace(soc, tx_desc, 3, ts->status);
#endif"""
    new = """#ifdef WLAN_FEATURE_WONDER_PASSTHROUGH
	dp_wonder_tx_trace(soc, tx_desc, 3, ts->status);
	if (tx_desc->nbuf && qdf_nbuf_len(tx_desc->nbuf) < 160)
		pr_info("Wonder TX comp len %u status %u cnt %u mcs %u bw %u peer %u tid %u\\n",
			(unsigned int)qdf_nbuf_len(tx_desc->nbuf), ts->status,
			ts->transmit_cnt, ts->mcs, ts->bw, ts->peer_id, ts->tid);
#endif"""
    assert old in t, "anchor missing"
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("dp_tx.c patched (completion rate info)")
else:
    print("already patched")
