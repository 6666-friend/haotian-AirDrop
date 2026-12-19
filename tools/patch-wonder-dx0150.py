#!/usr/bin/env python3
"""v0.15.0: print session maxTxPower / width for the passthrough peer."""
from pathlib import Path

F = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/wma/src/wma_wonder_peer_caps.c")
t = F.read_text()
old = """		pe_err("wt peer caps: width %u nss %u ht %d vht %d he %d mode %u",
		       params->ch_width, params->nss, ht_enabled, vht_enabled,
		       he_enabled, mode);"""
new = """		pe_err("wt peer caps: width %u nss %u ht %d vht %d he %d mode %u maxTxPower %d freq %u sess_width %u",
		       params->ch_width, params->nss, ht_enabled, vht_enabled,
		       he_enabled, mode, params->maxTxPower, session->curr_op_freq,
		       session->ch_width);"""
if old in t:
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("peer caps print extended")
elif "maxTxPower %d" in t:
    print("already")
else:
    raise SystemExit("anchor missing")
