#!/system/bin/sh
L=/sys/fs/pstore/console-ramoops-0
echo "=== wonder: lines in the crash log"
grep -n 'wonder' "$L" | tail -30
echo
echo "=== first 40 lines mentioning BUG/WARNING/Unable/hung/lockup/watchdog"
grep -nE 'Unable to handle|BUG:|WARNING:|hung task|soft lockup|watchdog|Internal error|Synchronous|panic' "$L" | head -40
echo
echo "=== total lines"
wc -l "$L"
