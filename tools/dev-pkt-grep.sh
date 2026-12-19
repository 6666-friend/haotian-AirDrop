#!/system/bin/sh
L=/data/local/tmp/airdrop2.log
echo "=== lines: $(wc -l < $L)"
echo "=== pkt lines"
grep -a 'pkt ' $L | tail -20
echo "=== XosEngine count: $(grep -ac XosEngine $L)"
grep -a XosEngine $L | tail -15
