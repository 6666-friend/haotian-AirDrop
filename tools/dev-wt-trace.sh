#!/system/bin/sh
echo "=== wondertap trace"
dmesg | grep -aE 'wt-init FAIL|Vendor init failed|wondertap|WonderTap' | tail -12
echo
echo "=== last qcacld error lines"
dmesg | grep -a 'peach_v2' | tail -8
