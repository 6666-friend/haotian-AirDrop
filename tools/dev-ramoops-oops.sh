#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
echo "=== oops header"
grep -nE 'Unable to handle|Internal error|Kernel panic|BUG:' "$L" | tail -6
echo
echo "=== pc / lr of the fault"
grep -nE '^\[[ 0-9.]+\][^]]*\] pc :|lr :' "$L" | tail -4
echo
echo "=== wonder-related last lines"
grep -n 'wonder' "$L" | tail -8
echo
echo "=== call trace after last Fault"
N=$(grep -n 'Call trace' "$L" | tail -1 | cut -d: -f1)
[ -n "$N" ] && sed -n "$((N)),$((N+16))p" "$L"
