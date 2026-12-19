#!/system/bin/sh
L=/data/local/tmp/airdrop.log
echo "=== any Receive/Receiver lines"
grep -ai 'receive' $L | grep -aiE 'MiShare|Awdl|AirDrop' | tail -20
echo "=== MiShare session starts (time range)"
grep -aE 'MiShare:AirDropService.*(started|start)' $L | head -20
echo "=== first/last MiShare lines"
grep -a 'MiShare:' $L | head -2 | cut -c1-120
grep -a 'MiShare:' $L | tail -2 | cut -c1-120
