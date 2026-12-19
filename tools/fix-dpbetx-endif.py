#!/usr/bin/env python3
from pathlib import Path

F = Path(str(Path.home()) + "/build/wlan-popsicle/qca-wifi-host-cmn/dp/wifi3.0/be/dp_be_tx.c")
t = F.read_text()
old = """	dp_peer_unref_delete(peer, DP_MOD_ID_TX);
}

QDF_STATUS
dp_tx_hw_enqueue_be(struct dp_soc *soc, struct dp_vdev *vdev,"""
new = """	dp_peer_unref_delete(peer, DP_MOD_ID_TX);
}
#endif

QDF_STATUS
dp_tx_hw_enqueue_be(struct dp_soc *soc, struct dp_vdev *vdev,"""
if old in t:
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("missing #endif added")
else:
    print("anchor not found / already fixed")
