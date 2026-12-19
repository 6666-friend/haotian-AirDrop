#!/system/bin/sh
L=/data/local/tmp/exp_trace8.log
grep -a 'XosEngine' $L | grep -aE 'election|channel sequence|switch channel' | head -10
echo "=== sync error count: $(grep -a 'XosEngine' $L | grep -ac 'Sync error')"
grep -a 'XosEngine' $L | grep -a 'Sync error' | tail -3
