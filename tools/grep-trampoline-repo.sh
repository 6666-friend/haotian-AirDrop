#!/usr/bin/env bash
cd /home/<user>/build/miairdrop-ref || exit 1
echo "=== repo mentions"
grep -rn 'Trampoline\|AirDropShare\|share sheet\|ShareSheet' README.md docs 2>/dev/null | head -20
echo
echo "=== any docs dir"
ls docs 2>/dev/null | head
echo
echo "=== source tests about send"
grep -rn 'AirDropSend\|sender' xos_bridge/*.cpp | head -20
