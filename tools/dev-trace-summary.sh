#!/system/bin/sh
L=/data/local/tmp/exp_trace8.log
echo "=== distinct interesting messages"
grep -aE 'TRACE|DEBUG' $L | sed -E 's/^.*XosEngine[^ ]* //; s/^[0-9-]+ [0-9:.]+ //' | sed -E 's/[0-9]+/N/g' | sort | uniq -c | sort -rn | head -25
echo "=== election/master/sync/presence"
grep -aiE 'election|master|presence|avail|chanseq|sync' $L | tail -15
