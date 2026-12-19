#!/usr/bin/env python3
from pathlib import Path

F = Path(str(Path.home()) + "/build/wlan-popsicle/qcacld-3.0/core/hdd/src/wlan_hdd_wondertap.c")
t = F.read_text()
old = "static bool wonder_rate_adaptation;\n"
new = """/* haotian: the fixed VHT MCS 9 vdev rate is not ACKed by the iPad (unicast
 * frames retry 16 times, no ACK); the firmware's per-peer rate adaptation is
 * required for sending. Verified 2026-12-19. */
static bool wonder_rate_adaptation = true;
"""
if old in t:
    t = t.replace(old, new, 1)
    F.write_text(t)
    print("wonder_rate_adaptation default -> true")
elif "static bool wonder_rate_adaptation = true" in t:
    print("already true")
else:
    raise SystemExit("anchor missing")
