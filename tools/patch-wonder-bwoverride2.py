#!/usr/bin/env python3
"""Extend the bw_override experiment: clamp the BW in the fixed-rate and
   rate-mask vendor commands as well, so the provider sees consistent values.
"""
from pathlib import Path

F = Path(str(Path.home()) + "/build/wonder-6.6/nl80211_ven_cmd.c")
t = F.read_text()

# fixed tx rate
old = """	params.mcs = nla_get_u8(tb[WONDER_VEN_ATTR_FIXED_TX_RATE_MCS]);

	pr_debug("Set fixed TX rate: preamble=%u, bw=%u, gi=%u, nss=%u, mcs=%u\\n","""
new = """	params.mcs = nla_get_u8(tb[WONDER_VEN_ATTR_FIXED_TX_RATE_MCS]);
	if (bw_override >= 0 && bw_override < params.bw)
		params.bw = bw_override;

	pr_debug("Set fixed TX rate: preamble=%u, bw=%u, gi=%u, nss=%u, mcs=%u\\n","""
if "if (bw_override >= 0 && bw_override < params.bw)" not in t:
    assert old in t
    t = t.replace(old, new, 1)
    print("fixed tx rate clamp added")

# tx rate mask
old2 = """	tx_rate_params.max_mcs = nla_get_u8(tb[WONDER_VEN_ATTR_TX_RATE_TEST_MCS]);
	pr_debug("Apply TX rate: max_preamble=%u, max_bw=%u, max_nss=%u, max_mcs=%u\\n","""
new2 = """	tx_rate_params.max_mcs = nla_get_u8(tb[WONDER_VEN_ATTR_TX_RATE_TEST_MCS]);
	if (bw_override >= 0 && bw_override < tx_rate_params.max_bw)
		tx_rate_params.max_bw = bw_override;
	pr_debug("Apply TX rate: max_preamble=%u, max_bw=%u, max_nss=%u, max_mcs=%u\\n","""
if "bw_override < tx_rate_params.max_bw" not in t:
    assert old2 in t
    t = t.replace(old2, new2, 1)
    print("rate mask clamp added")

F.write_text(t)
