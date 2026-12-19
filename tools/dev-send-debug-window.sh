#!/system/bin/sh
L=/data/local/tmp/send_debug.log
echo "=== XosEngine between 15:57:07 and 15:58:15 (no mdns)"
awk '$1=="12-19" && $2>="15:57:07" && $2<="15:58:15"' $L | grep -a 'XosEngine' | grep -av 'mdns bridge' | grep -aE 'pkt |peer|station|election|Sync|error|ERROR|WARN|warn' | head -50
echo
echo "=== MiShare (no mdns) between 15:57:08 and 15:58:15"
awk '$1=="12-19" && $2>="15:57:08" && $2<="15:58:15"' $L | grep -aE 'MiShare:' | grep -av 'mdns' | grep -avE 'DefaultDiscoveryListener|WifiP2p' | tail -25
