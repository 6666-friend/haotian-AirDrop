#!/system/bin/sh
echo "=== live logcat XosEngine"
logcat -d -b all 2>/dev/null | grep -a 'XosEngine' | tail -10
echo "=== file grep"
grep -ac 'XosEngine' /data/local/tmp/airdrop3.log
grep -a 'XosEngine' /data/local/tmp/airdrop3.log | tail -5
echo "=== xos_bridge running?"
ps -A 2>/dev/null | grep -i xos_bridge
echo "=== recent AirDropClient in file"
grep -a 'AirDropClient' /data/local/tmp/airdrop3.log | tail -5
