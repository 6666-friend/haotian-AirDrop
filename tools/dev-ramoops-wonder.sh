#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
echo "=== CFI traps in that boot: $(grep -ac 'CFI failure' $L)"
echo
echo "=== wonder / wondertap lines"
grep -aiE 'wonder' "$L" | tail -18
echo
echo "=== last 22 qcacld lines"
grep -a 'peach_v2' "$L" | tail -22
echo
echo "=== fault summary"
grep -aE 'Unable to handle|Internal error|Kernel panic|^\[[^]]*\] pc : ' "$L" | tail -6
