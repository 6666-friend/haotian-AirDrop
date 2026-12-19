#!/usr/bin/env python3
"""v0.12.0 instrumentation:
   - TX completion: add valid + ack_frame_rssi
   - peer caps build result: width/nss/ht/vht/he
   - fixed rate applied message at info level
"""
from pathlib import Path

# 1) dp_tx.c completion print
F = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_tx.c")
t = F.read_text()
old = """	if (tx_desc->nbuf && qdf_nbuf_len(tx_desc->nbuf) < 160)
		pr_info("Wonder TX comp len %u status %u cnt %u mcs %u bw %u peer %u tid %u\\n",
			(unsigned int)qdf_nbuf_len(tx_desc->nbuf), ts->status,
			ts->transmit_cnt, ts->mcs, ts->bw, ts->peer_id, ts->tid);"""
new = """	if (tx_desc->nbuf && qdf_nbuf_len(tx_desc->nbuf) < 160)
		pr_info("Wonder TX comp len %u status %u cnt %u mcs %u bw %u valid %u rssi %u peer %u tid %u\\n",
			(unsigned int)qdf_nbuf_len(tx_desc->nbuf), ts->status,
			ts->transmit_cnt, ts->mcs, ts->bw, ts->valid,
			ts->ack_frame_rssi, ts->peer_id, ts->tid);"""
if old in t:
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("dp_tx.c comp print extended")
elif "valid %u rssi" in t:
    print("dp_tx.c already extended")
else:
    raise SystemExit("dp_tx.c anchor not found")

# 2) peer caps result
F = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/wma/src/wma_wonder_peer_caps.c")
t = F.read_text()
if "wt peer caps:" not in t:
    old = """out:
	qdf_mem_free(scratch);
	return ret;
}"""
    new = """out:
	if (!ret)
		pe_err("wt peer caps: width %u nss %u ht %d vht %d he %d mode %u",
		       params->ch_width, params->nss, ht_enabled, vht_enabled,
		       he_enabled, mode);
	qdf_mem_free(scratch);
	return ret;
}"""
    assert old in t
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("wma_wonder_peer_caps.c patched")
else:
    print("peer caps already")

# 3) fixed rate applied
F = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c")
t = F.read_text()
if "WonderTap fixed rate applied" not in t:
    if "<linux/printk.h>" not in t:
        t = t.replace('#include "wlan_hdd_main.h"',
                      '#include "wlan_hdd_main.h"\n#include <linux/printk.h>', 1)
    old = """	hdd_debug("WonderTap fixed rate queued: preamble %u bw %u gi %u nss %u mcs %u code %#x",
		  params->preamble, params->bw, params->gi, params->nss,
		  params->mcs, rate_code);"""
    new = """	pr_info("WonderTap fixed rate applied: preamble %u bw %u gi %u nss %u mcs %u code %#x\\n",
		params->preamble, params->bw, params->gi, params->nss,
		params->mcs, rate_code);"""
    assert old in t, "fixed rate anchor missing"
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("wlan_hdd_wondertap.c patched")
else:
    print("fixed rate already")
