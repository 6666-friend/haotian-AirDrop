#!/usr/bin/env python3
"""Log the calling context around the passthrough channel-change wait.

qdf_wait_for_event_completion() returns QDF_STATUS_E_FAULT (-14) when it is
called with in_interrupt() true -- which also covers "BH disabled".  Our run
showed exactly -14 from hdd_wondertap_set_rx_channel, so print the context
counters right before and after the wait to confirm.

Usage: patch-wt-ctx-trace.py <wlan-popsicle root>
"""
import sys
from pathlib import Path

OLD = ("\tstatus = qdf_wait_for_event_completion(event, "
       "WLAN_PASSTHROUGH_CHANNEL_CHANGE_EVT);\n")
NEW = ("\thdd_info(\"wt pre-wait ctx: in_interrupt=%d in_softirq=%d preempt=0x%x \"\n"
       "\t\t \"cookie=0x%x\", in_interrupt(), in_softirq(), preempt_count(),\n"
       "\t\t event->cookie);\n"
       "\tstatus = qdf_wait_for_event_completion(event, "
       "WLAN_PASSTHROUGH_CHANNEL_CHANGE_EVT);\n"
       "\thdd_info(\"wt post-wait status=%d\", status);\n")

MARK = "wt pre-wait ctx"


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    p = (Path(sys.argv[1]) / "qcacld-3.0" / "core" / "hdd" / "src"
         / "wlan_hdd_main.c")
    text = p.read_text()
    if MARK in text:
        print("already patched")
        return
    n = text.count(OLD)
    if n != 1:
        sys.exit("expected 1 wait site, found %d" % n)
    p.write_text(text.replace(OLD, NEW))
    print("patched the passthrough channel wait with context tracing")


if __name__ == "__main__":
    main()
