set -u
echo "=== identity ==="
adb shell 'uname -a; cat /proc/version' 2>&1
echo
echo "=== root ==="
adb shell 'su -c id' 2>&1 | head -3
echo
echo "=== release props ==="
adb shell 'getprop ro.build.version.release; getprop ro.build.version.sdk; getprop ro.build.display.id; getprop ro.product.model' 2>&1
echo
echo "=== ABK / kernel manager packages ==="
adb shell 'pm list packages 2>/dev/null | grep -i -E "abk|kernelsu|sukisu|apatch|magisk|hy" ' 2>&1 | head -10
echo
echo "=== module dirs ==="
adb shell 'ls -la /vendor_dlkm/lib/modules/ 2>/dev/null | head -5; echo ---; ls /vendor_dlkm/lib/modules/ 2>/dev/null | grep -i -E "qca|cnss|mac80211|cfg80211" ' 2>&1
echo
echo "=== wlan module vermagic ==="
adb shell 'su -c "modinfo /vendor_dlkm/lib/modules/qca_cld3_peach_v2.ko 2>/dev/null | head -12"' 2>&1
echo
echo "=== hwid symbols exported? ==="
adb shell 'su -c "grep -i hwid /proc/kallsyms | head -10"' 2>&1
echo
echo "=== get_hw_country_version exported? ==="
adb shell 'su -c "grep -i hw_country /proc/kallsyms | head -5"' 2>&1
echo
echo "=== config.gz ? ==="
adb shell 'su -c "ls -la /proc/config.gz 2>/dev/null; zcat /proc/config.gz 2>/dev/null | grep -E \"^CONFIG_LOCALVERSION|^CONFIG_MODVERSIONS|^CONFIG_MODULE_SIG\" "' 2>&1 | head -10
