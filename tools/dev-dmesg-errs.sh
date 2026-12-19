#!/system/bin/sh
echo "=== recent dmesg: W/E lines mentioning peer / tx / rate"
dmesg | grep -aE 'peach_v2.*(\[E:|\[W:)' | grep -aiE 'peer|tx|rate|pass' | tail -20
echo
echo "=== last 12 dmesg lines"
dmesg | tail -12
