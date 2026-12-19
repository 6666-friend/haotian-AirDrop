#!/system/bin/sh
L=/data/local/tmp/exp_trace8.log
grep -aE 'election|channel sequence|switch channel|Sync error' $L | head -20
echo "=== count sync errors: $(grep -ac 'Sync error' $L)"
