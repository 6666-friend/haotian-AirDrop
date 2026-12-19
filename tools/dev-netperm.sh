#!/system/bin/sh
P=com.miui.mishare.connectivity
echo "=== requested/held NETWORK permissions"
dumpsys package $P 2>/dev/null | grep -iE 'NETWORK_FACTORY|NETWORK_SETTINGS|requested permissions' -A2 | head -20
echo
echo "=== permission definition"
dumpsys package android 2>/dev/null | grep -i -A6 'NETWORK_FACTORY' | head -12
echo
echo "=== lsposed present?"
ls /data/adb/modules 2>/dev/null | grep -i lsposed
pm list packages 2>/dev/null | grep -iE 'wonderstub|miairdrop' | head -5
echo
echo "=== netagent running?"
ps -A 2>/dev/null | grep -iE 'netagent|xosstub' | head -5
