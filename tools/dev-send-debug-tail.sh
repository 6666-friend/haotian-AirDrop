#!/system/bin/sh
L=/data/local/tmp/send_debug.log
echo "=== XosEngine after 15:57:09 (non-mdns)"
awk '$1=="12-19" && $2>="15:57:09" && $2<="15:58:30"' $L | grep -a 'XosEngine' | grep -av 'mdns' | grep -avE 'receive MIF|receive PSF|not handling|changed channel|Sync error' | tail -30
echo "=== MiShare AirDrop after 15:57:09"
awk '$1=="12-19" && $2>="15:57:09" && $2<="15:58:30"' $L | grep -aE 'MiShare:(AirDrop|Awdl|Plist)' | grep -av 'mdns' | tail -20
