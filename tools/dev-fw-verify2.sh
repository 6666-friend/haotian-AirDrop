#!/system/bin/sh
echo "=== cnss / wlan firmware info"
dmesg | grep -aiE 'cnss.*(fw|version|amss)|WLAN\.GNG|wlan.*fw.*ver' | tail -12
echo
echo "=== around the pcie probe (first 30 cnss lines)"
dmesg | grep -ai 'cnss' | head -25
echo
echo "=== did the loader open our file? (ueventd/direct)"
dmesg | grep -aiE 'haotian_peach_fw|direct firmware' | tail -10
echo
echo "=== ksud / sepolicy apply logs"
logcat -d -b all 2>/dev/null | grep -aiE 'ksud|sepolicy' | tail -12
