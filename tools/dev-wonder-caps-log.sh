#!/system/bin/sh
echo "=== dmesg passthru / wonder caps"
dmesg | grep -aiE 'passthru|wonder cap|wonder service|wmi_wonder|rate.adapt|bitmap' | tail -20
echo
echo "=== all lines with 'Wonder' this boot"
dmesg | grep -ai 'wonder' | grep -aiE 'cap|bitmap|service' | tail -20
