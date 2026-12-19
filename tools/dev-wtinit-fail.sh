#!/system/bin/sh
echo "=== wt init / fail lines"
dmesg | grep -aE 'wt-init|wondertap|WT_FAIL|wt-init FAIL' | tail -25
echo "=== [E:] HDD lines"
dmesg | grep -a '\[E:HDD\]' | tail -20
echo "=== any -95"
dmesg | grep -aE 'EOPNOTSUPP|not supported|-95' | tail -10
