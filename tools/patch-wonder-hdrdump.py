#!/usr/bin/env python3
"""Dump the 802.11 header of small frames both ways:
   RX: invalid-peer raw frames (the iPad's SYN/SYN-ACK) in dp_rx.c
   TX: raw frames sent to the firmware (our SYN/SYN-ACK) in wlan_hdd_tx_rx.c
"""
from pathlib import Path

# --- RX: dp_rx.c dp_wonder_rx_invalid_peer
F = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/dp_rx.c")
t = F.read_text()
if "Wonder raw RX hdr" not in t:
    old = """		qdf_nbuf_set_raw_frame(nbuf, 1);
		delivery_status = dp_rx_deliver_raw_passthru(vdev, nbuf, NULL, 0);"""
    new = """		qdf_nbuf_set_raw_frame(nbuf, 1);
		if (length < 160)
			pr_info("Wonder raw RX hdr len %u %*phN\\n", length, 40,
				qdf_nbuf_data(nbuf));
		delivery_status = dp_rx_deliver_raw_passthru(vdev, nbuf, NULL, 0);"""
    assert old in t, "rx anchor missing"
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("dp_rx.c patched")
else:
    print("dp_rx.c already")

# --- TX: wlan_hdd_tx_rx.c hdd_hard_start_xmit_passthru
F = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_tx_rx.c")
t = F.read_text()
if "Wonder raw TX hdr" not in t:
    if "<linux/printk.h>" not in t:
        t = t.replace("#include <linux/ieee80211.h>",
                      "#include <linux/ieee80211.h>\n#include <linux/printk.h>", 1)
    old = """	if (unlikely(!hdd_wonder_prepare_raw_tx(skb, &txd))) {
		hdd_dp_err_rl("invalid Wonder raw TX envelope");
		goto drop;
	}"""
    new = """	if (unlikely(!hdd_wonder_prepare_raw_tx(skb, &txd))) {
		hdd_dp_err_rl("invalid Wonder raw TX envelope");
		goto drop;
	}
	if (skb->len < 160)
		pr_info("Wonder raw TX hdr len %u %*phN\\n", skb->len, 40,
			skb->data);"""
    assert old in t, "tx anchor missing"
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("wlan_hdd_tx_rx.c patched")
else:
    print("wlan_hdd_tx_rx.c already")
