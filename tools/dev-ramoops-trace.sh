#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
echo "=== wt-init FAIL lines"
grep -a 'wt-init FAIL' "$L" | tail -6
echo
echo "=== wondertap / WonderTap / Vendor init"
grep -aE 'wondertap|WonderTap|Vendor init failed' "$L" | tail -10
echo
echo "=== CFI traps: $(grep -ac 'CFI failure' $L)  |  panics: $(grep -ac 'Kernel panic' $L)"
