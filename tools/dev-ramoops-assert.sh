#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
echo "=== assert / CFI lines"
grep -E 'cmnos_assert|CFI failure|Asserted in' "$L" | tail -6
echo
echo "=== qcacld lines in the last 40 s before the fault"
grep 'peach_v2' "$L" | tail -12
echo
echo "=== mhi lines"
grep -iE 'mhi .*(assert|error|reset|sys err)' "$L" | tail -6
