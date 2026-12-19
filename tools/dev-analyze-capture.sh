#!/system/bin/sh
L=/data/local/tmp/airdrop.log
echo "=== capture size: $(wc -l < $L) lines, last ts:"
tail -1 $L | cut -c1-40
echo
echo "=== MiShare Awdl/AirDrop/XosEngine lines"
grep -aE 'MiShare:(Awdl|AirDrop)|XosEngine' $L | tail -80
